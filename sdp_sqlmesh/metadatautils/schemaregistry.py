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
    "enum": "VARCHAR",
    "decimal": lambda ft: f"DECIMAL({ft.get('precision')}, {ft.get('scale')})"
    if ft.get("precision") and ft.get("scale")
    else "DECIMAL",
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
            schema_yaml = avro_to_trino_yaml(schema_str, topic_name)
            all_schemas.append(schema_yaml)

    except KeyError as e:
        print(f"KeyError: {e}")
    except Exception as e:
        print(f"Error processing subject {subject}: {e}")

    return all_schemas


def resolve_field_type(field_type):
    # If field_type is a list, pick the non-null type.
    if isinstance(field_type, list):
        field_type = pick_non_null(field_type)

    # If field_type is a dict, handle composite types or use TYPE_MAPPING for others.
    if isinstance(field_type, dict):
        base = field_type.get("type")
        # Handle map types separately since they are composite.
        if base == "map":
            # If map values are a record, process its fields recursively.
            if (
                isinstance(field_type.get("values"), dict)
                and field_type["values"].get("type") == "record"
            ):
                map_columns = {}
                for map_field in field_type["values"]["fields"]:
                    map_columns[map_field["name"]] = resolve_field_type(
                        map_field["type"]
                    )
                return {"type": "MAP", "columns": map_columns}
            else:
                return {"type": "MAP", "columns": {"value": "VARCHAR"}}
        # Handle enums.
        elif base == "enum":
            return TYPE_MAPPING.get("enum", "VARCHAR")
        # Use the "logicalType" key to handle decimal via the mapping.
        elif field_type.get("logicalType") == "decimal":
            return TYPE_MAPPING["decimal"](field_type)
        else:
            # For other dict types, use the inner "type" to lookup.
            return TYPE_MAPPING.get(base, "VARCHAR")
    else:
        # If it's not a dict, assume it's a simple type string.
        return TYPE_MAPPING.get(field_type, "VARCHAR")


def pick_non_null(values):
    for value in values:
        if value != "null":
            return value
    return "null"


def avro_to_trino_yaml(json_input, topic):
    # Parse the JSON input
    if isinstance(json_input, dict):
        data = json_input
    else:
        data = json.loads(json_input)

    # Extract the fields
    fields = data["fields"]
    records = []

    def process_columns(fields):
        columns = {}
        for field in fields:
            field_name = field["name"]
            columns[field_name] = resolve_field_type(field["type"])
        return columns

    # If the schema contains "data" or "headers" as top-level fields,
    # process them as separate records.
    if any(field["name"] in ["data", "headers"] for field in fields):
        for field in fields:
            if field["name"] == "data":
                data_columns = process_columns(field["type"]["fields"])
                records.append({"record": "data", "columns": data_columns})
            elif field["name"] == "headers":
                headers_columns = process_columns(field["type"]["fields"])
                records.append({"record": "headers", "columns": headers_columns})
    else:
        # Otherwise, treat all fields as part of a single record.
        default_columns = process_columns(fields)
        records.append({"record": "root", "columns": default_columns})

    return {"name": topic, "records": records}


def write_to_yaml_file(all_schemas, output_file):
    # Convert to YAML and write to file
    with open(output_file, "w") as file:
        yaml.dump({"version": 2, "schemas": all_schemas}, file, sort_keys=False)


# Adding raise ValueError invalidates all rhs models for some reaon, possibly a bug?
"""def extract_columns(yaml_data, topic_name, record):
    try:
        for schema in yaml_data["schemas"]:
            if schema["name"] == topic_name:
                for rec in schema["records"]:
                    if rec["record"] == record:
                        columns = rec["columns"]
                        return process_columns(columns, topic_name)
                raise ValueError(
                    f"Record '{record}' not found in topic '{topic_name}'."
                )
        raise ValueError(f"Topic name '{topic_name}' not found in YAML data.")
    except KeyError as e:
        raise KeyError(f"Missing key in YAML data: {e}")
    except Exception as e:
        raise Exception(f"An error occurred while extracting columns: {e}")"""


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
