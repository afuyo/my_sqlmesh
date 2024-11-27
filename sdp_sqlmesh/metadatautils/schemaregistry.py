import json
import yaml
import requests

# Base URL of the Confluent Schema Registry
BASE_URL = (
    "https://tryg360-subscription-schema-registry-prod-oke-thor.k8s.tryg.net/subjects/"
)

TYPE_MAPPING = {
    "string": "VARCHAR",
    "int": "INTEGER",
    "boolean": "BOOLEAN",
    "long": "BIGINT",
    "number": "FLOAT",  # need to verify
    "double": "DOUBLE",  # need to verify
}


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
    all_schemas = []
    try:
        avro_topics = yaml_data["spec"]["topics"]["avro"]

        for topic in avro_topics:
            topic_name = topic["name"]
            subject = f"{topic_name}-value"

            schema_str = get_schema_for_version(subject)
            schema_yaml = _json_to_custom_yaml(schema_str, topic_name)
            all_schemas.append(schema_yaml)

    except KeyError as e:
        print(f"KeyError: {e}")
    except Exception as e:
        print(f"Error processing subject {subject}: {e}")

    return all_schemas


def pick_non_null(values):
    for value in values:
        if value != "null":
            return value
    return "null"


def _json_to_custom_yaml(json_input, topic):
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
                field_type = pick_non_null(field_type)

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
                # columns[field_name] = "ENUM" # Not supported in SQLMesh
                columns[field_name] = "VARCHAR"
            else:
                columns[field_name] = TYPE_MAPPING.get(field_type, "VARCHAR")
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


def extract_columns(yaml_data, topic_name, record):
    try:
        for schema in yaml_data["schemas"]:
            if schema["name"] == topic_name:
                for rec in schema["records"]:
                    if rec["record"] == record:
                        columns = rec["columns"]
                        return process_columns(columns, topic_name)
        raise ValueError(f"Topic name '{topic_name}' not found in YAML data.")
    except KeyError as e:
        raise KeyError(f"Missing key in YAML data: {e}")
    except Exception as e:
        raise Exception(f"An error occurred while extracting columns: {e}")


def _process_columns(columns, name):
    result = {}
    for col_name, col_type in columns.items():
        if isinstance(col_type, dict) and col_type.get("type") == "MAP":
            map_columns = []
            for sub_col_name, sub_col_type in col_type["columns"].items():
                if sub_col_name == "value":
                    map_columns.append(sub_col_type)
                else:
                    map_columns.append({sub_col_name: [sub_col_type]})
            result[col_name] = ["MAP"] + map_columns
        else:
            result[col_name] = [col_type]
    return {name: result}


def process_columns(columns, name):
    result = []
    for col_name, col_type in columns.items():
        if isinstance(col_type, dict) and col_type.get("type") == "MAP":
            map_columns = []
            for sub_col_name, sub_col_type in col_type["columns"].items():
                if sub_col_name == "value":
                    map_columns.append(sub_col_type)
                else:
                    map_columns.append({sub_col_name: [sub_col_type]})
            result.append({col_name: ["MAP"] + map_columns})
        else:
            result.append({col_name: [col_type]})
    return result, name
