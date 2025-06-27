from sqlmesh import macro
import yaml
import os


def fetch_columns_by_name(yaml_file_path, table_name):
    """
    Fetch column names for a specific table based on the 'name' field in the YAML file.

    Args:
        yaml_file_path (str): Path to the YAML file.
        table_name (str): The name of the table to fetch columns for.

    Returns:
        list: A list of column names for the specified table.
    """
    if not os.path.exists(yaml_file_path):
        return ["source.*"]
    with open(yaml_file_path, "r") as file:
        data = yaml.safe_load(file)

    for table in data:
        if table.get("name") == table_name:
            return list(table.get("columns", {}).keys())

    return ["source.*"]


@macro()
def all_columns_of_external_model(evaluator, table_name: str) -> str:
    """
    Macro to fetch all columns of an external model, as @STAR does not work in GROUP BY.
    Args:
        evaluator: The evaluator context.
        table_name (str): The name of the external model.
    Returns:
        list: A list of all column names in the external model.
    """
    cols = fetch_columns_by_name("sdp_sqlmesh/external_models.yaml", table_name)
    exclude = {"kafka_headers", "iceberg_timestamp"}
    cols = [col for col in cols if col not in exclude]
    return cols
