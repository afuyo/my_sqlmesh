from sqlglot import exp
import yaml


def get_dts_columns(table_names: list[str], schema):
    # Define the path to the YAML file
    yaml_file_path = "sdp_sqlmesh/metadata-layer.yaml"
    # Open and read the YAML file
    with open(yaml_file_path, "r") as file:
        yaml_content = yaml.safe_load(file)

    # Initialize an empty list to hold meta_load_dts columns
    dts_columns_list = []

    for table in yaml_content:
        # Check if the table name is in the list of tables
        if table["name"] in table_names:
            # meta_load_dts columnn will always be there
            if "meta_load_dts" in table["columns"]:
                formatted_column = f"{table['name']}.meta_load_dts::timestamp(6)"
                dts_columns_list.append(formatted_column)
            else:
                raise Exception(
                    f"meta_load_dts column not found in table {table['name']}"
                )
    return dts_columns_list


def get_select_columns(table_name, schema):
    # Define the path to the YAML file
    yaml_file_path = "sdp_sqlmesh/metadata-layer.yaml"

    # Open and read the YAML file
    with open(yaml_file_path, "r") as file:
        yaml_content = yaml.safe_load(file)

    # Initialize an empty list to hold columns and their data types in the specified format
    columns_list = []
    core_domains = [
        "accounting",
        "activity",
        "agreement",
        "claim",
        "finance",
        "claims_lifecycle_managment",
        "document_and_communication",
        "finance",
        "marketing",
        "party",
        "physical_object",
        "place",
        "role_and_relationship",
    ]
    # Search for the specified table and extract its columns
    for table in yaml_content:
        if (
            table["name"] == table_name
            and (table["schema"] == schema or table["schema"] in core_domains)
        ):  # fetch specific schem for int layer. the other consumption pattern is from enr layer.
            for column_name, data_type in table["columns"].items():
                # Format each column and its data type as specified
                formatted_column = f"{column_name}::{data_type} as {column_name}"
                columns_list.append(formatted_column)
            break  # Exit the loop once the table is found and processed
    return columns_list


def get_select_column_no_dts(table_name, domain):
    columns = get_select_columns(table_name, domain)
    return [col for col in columns if "meta_load_dts" not in col]


def generate_greatest_meta_load_dts(table_names: list[str] = [], domain=None):
    columns = get_dts_columns(table_names, domain)

    # Generate all rotations of the list
    rotations = [columns[i:] + columns[:i] for i in range(len(columns))]

    # Generate coalesce expressions for each rotation
    coalesce_expressions = [
        f"coalesce({', '.join(rotation)})" for rotation in rotations
    ]

    # Wrap the coalesce expressions in the greatest function and add alias
    greatest_meta_load_dts = (
        f"greatest({', '.join(coalesce_expressions)}) as meta_load_dts"
    )

    return [greatest_meta_load_dts]


def get_table_schema(table_name):
    # Define the path to the YAML file
    yaml_file_path = "sdp_sqlmesh/metadata-layer.yaml"

    # Open and read the YAML file
    with open(yaml_file_path, "r") as file:
        yaml_content = yaml.safe_load(file)

    # Search for the specified table and return its schema
    for table in yaml_content:
        if table["name"] == table_name:
            return table["schema"]

    # If the table is not found, raise an exception
    raise Exception(
        f"Table '{table_name}' not found in the sdp_sqlmesh/metadata-layer.yaml file."
    )


def get_cte_query(table_name, select_columns, filter_condition="1=1"):
    schema = get_table_schema(table_name)
    return (
        exp.select(*select_columns)
        .from_(f"w41.{schema}.{table_name}")
        .where(filter_condition)
    )
