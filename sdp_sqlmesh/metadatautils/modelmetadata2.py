from sqlglot import exp
import yaml
from pathlib import Path
import logging

PROJECT_PATH = Path(__file__).parent.parent.resolve()
# CODEGEN_PATH = PROJECT_PATH / "scripts" / "codegen"
assert (PROJECT_PATH / "config.yaml").exists()


def get_cte_query(table_name, select_columns, filter_condition="1=1"):
    logger = logging.getLogger("metadatautils")
    # logger = logging.getLogger(__name__)

    schema = get_table_schema(table_name)

    logger.info(
        f"This is an info message from get_cte_query() for {schema}.{table_name}"
    )

    expression = (
        exp.select(*select_columns)
        .from_(f"w41.{schema}.{table_name}")
        .where(filter_condition)
    )

    logger.info(f"CTE expression for {schema}.{table_name} : {expression}")

    return expression


def get_cte_int_query(table_name, select_columns, schema, filter_condition="1=1"):
    return (
        exp.select(*select_columns)
        .from_(f"w41.{schema}.{table_name}")
        .where(filter_condition)
    )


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


def get_select_columns(table_name, schema, reduced=False):
    logger = logging.getLogger("metadatautils")

    mvp_columns = load_select_columns_from_yaml(schema)
    select_all_columns = _get_all_select_columns(table_name, schema)
    logger.info(
        f"get_select_columns()-select_all_columns for {schema}.{table_name} : {select_all_columns}"
    )

    if reduced:
        # select only columns defined in mvp_columns.yaml
        reduced_columns = [item for item in select_all_columns if item in mvp_columns]
        logger.info(f"reduce_columns for {schema}.{table_name}: {reduced_columns}")
        return reduced_columns
    else:
        # return all columns
        return _get_all_select_columns(table_name, schema)


def _get_all_select_columns(table_name, schema):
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


def get_select_column_no_dts(table_name, domain, reduced=False):
    columns = get_select_columns(table_name, domain, reduced)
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


def load_select_columns_from_yaml(domain):
    """
    Loads a select columns from a metadata YAML file.

    Args:
        file_path (str): Path to the metadata YAML file.

    Returns:
        set: A set containing the select columns, or an empty set if the file doesn't exist or an error occurs.
    """

    file_path = PROJECT_PATH / "models" / domain / "mvp_columns.yaml"

    try:
        with file_path.open("r") as f:
            metadata = yaml.safe_load(f)
            global_list = metadata.get("global_list", [])
            if isinstance(global_list, list):
                return set(global_list)
    except yaml.YAMLError as e:
        logging.error(f"YAML parsing error: {e}")
    except Exception as e:
        logging.error(f"Unexpected error loading metadata file: {e}")

    return set()
