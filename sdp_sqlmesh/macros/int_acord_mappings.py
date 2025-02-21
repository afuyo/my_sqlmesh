from sqlmesh import macro
from metadatautils.schemaregistry import parse_yaml_file

DATAOBJECTMAPPINGS = parse_yaml_file("sdp_sqlmesh/tosca_sales_productagreement.yaml")


@macro()
def hex_to_decimal(evaluator, hex_value: str, alias: str = "decimal_string"):
    return f"""
CAST(
  CAST(from_base(substr({hex_value}, 1, 8), 16) AS DECIMAL(38,0)) * 4294967296 +
  CAST(from_base(substr({hex_value}, 9, 8), 16) AS DECIMAL(38,0))
AS VARCHAR) AS {alias}
"""


@macro()
def rename_ehs_to_acord(evaluator, source_name) -> list:
    """
    This macro is used to rename the raw columns based on the metadata file DATAOBJECTMAPPINGS
    It hadles EHS Toscas
    """
    mappings = process_data_object_mappings(DATAOBJECTMAPPINGS, str(source_name))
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
        for source_column, target_column in columns.items():
            sql_statements.append(f"{source_column} as {target_column}")
    return sql_statements


def process_data_object_mappings(yaml_data, source_name):
    # Initialize the result dictionary
    result = {}

    # Iterate through the dataObjectMappings to find the specified sourceDataObjects name
    for item in yaml_data["dataObjectMappings"]:
        print(item["name"])
        for source in item["sourceDataObjects"]:
            print(source)
            if source["name"] == source_name:
                target_name = item["targetDataObject"]["name"]
                mappings = {}

                # Iterate through dataItemMappings to build the source-to-target mappings
                for mapping in item["dataItemMappings"]:
                    source_item_name = mapping["sourceDataItems"][0]["name"]
                    target_item_name = mapping["targetDataItem"]["name"]

                    mappings[source_item_name] = target_item_name
                # Add the mappings to the result dictionary
                result[target_name] = mappings

    return result


"""
Returns a dictionary of source-to-target mappings for a given dataObjectMapping name.
eg.
process_data_object_mappings2(DATAOBJECTMAPPINGS, "ehs_tosca_sagstyrakt2a-to-int_agreementstatuschangingactivity")

"""


def process_data_object_mappings2(yaml_data, mapping_name):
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

                    mappings[source_item_name] = target_item_name
                # Add the mappings to the result dictionary
                result[target_name] = mappings

    return result


"""
# test

# result = process_data_object_mappings(DATAOBJECTMAPPINGS, "ehs_tosca_policy")
# result2 = process_data_object_mappings2(DATAOBJECTMAPPINGS, "ehs_tosca_policy-to-int_productagreement_dk")
result2 = process_data_object_mappings2(
    DATAOBJECTMAPPINGS, "ehs_tosca_sagstyrakt2a-to-int_agreementstatuschangingactivity"
)

# print(result)
print(result2)
print(generate_acord_mappings(result2))
"""
