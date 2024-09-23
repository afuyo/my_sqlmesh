import json
import yaml
import requests

# Base URL of the Confluent Schema Registry
BASE_URL = (
    "https://tryg360-subscription-schema-registry-dev-oke-khors.k8s.tryg.net/subjects/"
)


# Custom exception for HTTP errors
class HTTPRequestError(Exception):
    pass


# Parse the YAML file
def parse_yaml_file(yaml_file):
    with open(yaml_file, "r") as file:
        data = yaml.safe_load(file)
    return data


# Function to get the schema for a specific version of a subject
def get_schema_for_version(subject):
    url = f"{BASE_URL}{subject}/versions/latest"
    response = requests.get(url)

    if response.status_code == 200:
        return response.json()["schema"]  # Return the schema
    else:
        print(f"Error fetching schema for {subject}: {response.status_code}")
        raise HTTPRequestError(
            f"Error fetching schema for subject: {response.status_code}"
        )


# Function to process topics and fetch schemas
def process_topics(yaml_data):
    avro_topics = yaml_data["spec"]["kafka"]["topics"]["avro"]
    all_schemas = []

    for topic in avro_topics:
        subject = f"{topic}-value"
        print(f"\nProcessing subject: {subject}")

        try:
            schema_str = get_schema_for_version(subject)
            schema_yaml = json_to_custom_yaml(schema_str, topic)
            all_schemas.append(schema_yaml)

        except Exception as e:
            print(f"Error processing subject {subject}: {e}")

    return all_schemas


def json_to_custom_yaml(json_input, topic):
    # Parse the JSON input
    data = json.loads(json_input)

    # Extract the fields
    fields = data["fields"]

    # Initialize the records list
    records = []

    def process_columns(fields):
        columns = {}
        for field in fields:
            field_name = field["name"]
            field_type = field["type"]

            if isinstance(field_type, list):
                field_type = (
                    field_type[1] if isinstance(field_type[1], dict) else field_type[0]
                )

            if isinstance(field_type, dict) and field_type.get("type") == "map":
                if (
                    isinstance(field_type["values"], dict)
                    and field_type["values"].get("type") == "record"
                ):
                    map_columns = {}
                    for map_field in field_type["values"]["fields"]:
                        map_columns[map_field["name"]] = "VARCHAR"
                    columns[field_name] = {"type": "MAP", "columns": map_columns}
                else:
                    columns[field_name] = {
                        "type": "MAP",
                        "columns": {"value": "VARCHAR"},
                    }
            elif isinstance(field_type, dict) and field_type.get("type") == "enum":
                columns[field_name] = "ENUM"
            else:
                columns[field_name] = "VARCHAR"
        return columns

    # Process the main fields
    for field in fields:
        if field["name"] == "data":
            data_columns = process_columns(field["type"]["fields"])
            records.append({"record": "data", "columns": data_columns})
        elif field["name"] == "headers":
            headers_columns = process_columns(field["type"]["fields"])
            records.append({"record": "headers", "columns": headers_columns})
        # Skip 'beforeData'

    # Construct the final YAML structure
    yaml_structure = {"name": topic, "records": records}

    return yaml_structure


def write_to_yaml_file(all_schemas, output_file):
    # Convert to YAML and write to file
    with open(output_file, "w") as file:
        yaml.dump({"version": 2, "schemas": all_schemas}, file, sort_keys=False)


def main():
    yaml_file = "Config.yaml"  # Path to your YAML file
    yaml_data = parse_yaml_file(yaml_file)

    # Process topics to get schemas and collect them
    all_schemas = process_topics(yaml_data)

    # Write all collected schemas to a single YAML file
    output_file = "schema_registry.yaml"
    write_to_yaml_file(all_schemas, output_file)
    print(f"YAML output has been written to '{output_file}'.")


if __name__ == "__main__":
    main()
