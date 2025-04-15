from pathlib import Path
from sqlmesh import macro
from metadatautils.schemaregistry import parse_yaml_file

PROJECT_PATH = Path(__file__).parent.parent.resolve()


@macro()
def hex_to_decimal(evaluator, hex_value: str, alias: str = "decimal_string"):
    return f"""
TRY(
    CAST(
  CAST(from_base(substr({hex_value}, 1, 8), 16) AS DECIMAL(38,0)) * 4294967296 +
  CAST(from_base(substr({hex_value}, 9, 8), 16) AS DECIMAL(38,0))
AS VARCHAR)
    ) AS {alias}
"""


@macro()
def hex_to_decimal2(evaluator, hex_value: str):
    return f"""
TRY(
    CAST(
  CAST(from_base(substr({hex_value}, 1, 8), 16) AS DECIMAL(38,0)) * 4294967296 +
  CAST(from_base(substr({hex_value}, 9, 8), 16) AS DECIMAL(38,0))
AS VARCHAR)
    )
"""


@macro()
def rename_ehs_to_acord(evaluator, mapping_name, mapping_file) -> list:
    """
    This macro is used to rename the raw columns based on the metadata file DATAOBJECTMAPPINGS
    It hadles EHS Toscas
    """
    mapping_file = str(mapping_file).replace('"', "")
    data_object_mapping = parse_yaml_file(mapping_file)
    mappings = process_data_object_mappings(data_object_mapping, str(mapping_name))
    sql_statements = generate_acord_mappings(mappings)

    return sql_statements


@macro()
def rename_ehs_to_acord2(evaluator, mapping_name, domain) -> list:
    """
    This macro is used to rename the raw columns based on the metadata file DATAOBJECTMAPPINGS
    It hadles EHS Toscas
    """
    dataobjectmappings_path = (
        PROJECT_PATH / "models" / domain / "dataobjectmappings.yaml"
    )
    dataobjectmappings = parse_yaml_file(dataobjectmappings_path)
    mappings = process_data_object_mappings(dataobjectmappings, str(mapping_name))
    sql_statements = generate_acord_mappings(mappings)

    return sql_statements


def generate_acord_mappings(mapping):
    """
    Given a dictionary with table names as keys and a dictionary of column mappings as values,
    returns a list of SQL alias statements in the format: "source_column as target_column".

    Args:
        mapping (dict): Dictionary with table keys and inner dictionaries mapping source to target columns.

    Returns:
        list: List of strings with SQL alias statements.
    """
    sql_statements = []
    for table, columns in mapping.items():
        for target_column, source_column in columns.items():
            sql_statements.append(f"{source_column} as {target_column}")
    return sql_statements


def process_data_object_mappings(yaml_data, mapping_name):
    # Initialize the result dictionary
    result = {}

    # Iterate through the dataObjectMappings to find the specified sourceDataObjects name
    for item in yaml_data["dataObjectMappings"]:
        if item["name"] == mapping_name:
            for source in item["sourceDataObjects"]:
                target_name = item["targetDataObject"]["name"]
                mappings = {}

                # Iterate through dataItemMappings to build the source-to-target mappings
                for mapping in item["dataItemMappings"]:
                    source_item_name = mapping["sourceDataItems"][0]["name"]
                    target_item_name = mapping["targetDataItem"]["name"]

                    # We will have same source items mapping to several target items. let's use source item name as key. always unique
                    mappings[target_item_name] = source_item_name
                # Add the mappings to the result dictionary
                result[target_name] = mappings

    return result
