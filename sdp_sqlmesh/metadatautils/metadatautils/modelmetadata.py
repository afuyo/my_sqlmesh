from sqlglot import exp
import yaml
def get_select_columns(table_name):
    if table_name == "enr_partyroleinagreement":
        return ["enr_partyroleinagreement.playingpartypartykey::text", "enr_partyroleinagreement.partyroleinagreement_id::text", "enr_partyroleinagreement.meta_load_dts::timestamp"]
    elif table_name == "enr_group":
        return ["enr_group.group_id::text", "enr_group.meta_load_dts::timestamp", "enr_group.group_party_fk::text"]
    else:
        raise ValueError("Invalid table name provided")
def get_select_columns_from_yaml(table_name):
    # Define the path to the YAML file
    yaml_file_path = 'metadata-layer.yaml'
    
    # Open and read the YAML file
    with open(yaml_file_path, 'r') as file:
        yaml_content = yaml.safe_load(file)
    
    # Initialize an empty list to hold columns and their data types in the specified format
    columns_list = []
    
    # Search for the specified table and extract its columns
    for table in yaml_content:
        if table['name'] == table_name:
            for column_name, data_type in table['columns'].items():
                # Format each column and its data type as specified
                formatted_column = f'"{column_name}::{data_type}"'
                columns_list.append(formatted_column)
            break  # Exit the loop once the table is found and processed
    
    return columns_list

# Example usage
table_name = '"iceberg"."sdp"."enr_group"'
columns_and_types = get_select_columns_from_yaml(table_name)
print(columns_and_types)

def get_select_column_no_dts(table_name):
    columns = get_select_columns(table_name)
    return [col for col in columns if "meta_load_dts" not in col]

def generate_greatest_meta_load_dts():
    columns = [
        "enr_partyroleinagreement.meta_load_dts::timestamp",
        "enr_group.meta_load_dts::timestamp"
    ]

    # Generate all rotations of the list
    rotations = [columns[i:] + columns[:i] for i in range(len(columns))]

    # Generate coalesce expressions for each rotation
    coalesce_expressions = [
        f"coalesce({', '.join(rotation)})"
        for rotation in rotations
    ]

    # Wrap the coalesce expressions in the greatest function and add alias
    greatest_meta_load_dts = f"greatest({', '.join(coalesce_expressions)}) as meta_load_dts"

    return [greatest_meta_load_dts]

def get_cte_query(table_name, select_columns, filter_condition="1=1"):
    return exp.select(*select_columns).from_(f"iceberg.sdp.{table_name}").where(filter_condition)