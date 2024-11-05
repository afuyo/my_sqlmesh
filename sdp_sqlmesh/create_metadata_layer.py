import os
import trino
import yaml
import re


# Function to load environment variables from the config file
def load_config(config_path):
    with open(config_path, "r") as file:
        config = yaml.safe_load(file)
    return config


def load_config_with_env_vars(config_path):
    # Read the YAML file content
    with open(config_path, "r") as file:
        config_content = file.read()

    # Find all placeholders for environment variables
    placeholders = re.findall(r"\{\{\s*env_var\(\'(.*?)\'\)\s*\}\}", config_content)

    # Replace each placeholder with the corresponding environment variable value
    for var in placeholders:
        env_value = os.getenv(var, f"NOT_SET_{var}")
        config_content = config_content.replace(
            f"{{{{ env_var('{var}') }}}}", env_value
        )

    # Parse the modified string with YAML
    config = yaml.safe_load(config_content)

    return config


# Function to fetch environment variables
def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)


# Load configuration
config_path = "sdp_sqlmesh/config.yaml"
config = load_config_with_env_vars(config_path)
trino_config = config["gateways"]["trino_gateway"]["connection"]

# Establish Trino connection
conn = trino.dbapi.connect(
    host=get_env_var("TRINO_URL"),
    port=trino_config["port"],
    user=get_env_var("scoped_db_user"),
    catalog=trino_config["catalog"],
    schema="information_schema",
    http_scheme=trino_config["http_scheme"],
    auth=trino.auth.BasicAuthentication(
        get_env_var("scoped_db_user"), get_env_var("scoped_db_pass")
    ),
)


query = """
SELECT table_catalog, table_schema, table_name, column_name, data_type
 FROM w41.information_schema.columns
 WHERE table_schema <> 'sdp' AND table_name like ('enr_%')
 and table_schema in ('activity','agreement','claim','finance','marketing','party','physical_object','place','role_and_relationship')

 union all
 SELECT table_catalog, table_schema, table_name, column_name, data_type
 FROM w41.information_schema.columns
 WHERE table_schema <> 'sdp' AND table_name like ('int_%')
 and table_schema in ('sales','sales_affinity')
"""


# query = """
# SELECT table_catalog, table_schema, table_name, column_name, data_type
# FROM iceberg.information_schema.columns
# WHERE table_schema <> 'sdp' AND table_name like ('enr_%')
# and table_schema in ('activity','agreement','claim','finance','marketing','party','physical_object','place','role_and_relationship')
# """

# Execute the query
# query = """
# SELECT table_catalog, table_schema, table_name, column_name, data_type
# FROM iceberg.information_schema.columns
# WHERE table_schema <> 'sdp' AND table_name like ('enr_%')
# """

# query = """
# SELECT table_catalog, table_schema, table_name, column_name, data_type
# FROM iceberg.information_schema.columns
# WHERE table_schema = 'dbo'
# """
cur = conn.cursor()
cur.execute(query)
rows = cur.fetchall()

# Process the results into the desired format
metadata = {}
for row in rows:
    catalog, schema, table, column, data_type = row
    table_key = f"{schema}.{table}"  # Include schema in the table_key
    if table_key not in metadata:
        metadata[table_key] = {"schema": schema, "columns": {}}
    metadata[table_key]["columns"][column] = data_type.upper()

# Create YAML structure with schema included
yaml_data = []
for table_key, info in metadata.items():
    table_dict = {
        "name": table_key.split(".")[1],
        "schema": info["schema"],
        "columns": info["columns"],
    }
    yaml_data.append(table_dict)

# Write to YAML file
output_path = "sdp_sqlmesh/metadata-layer.yaml"
with open(output_path, "w") as yaml_file:
    yaml.dump(yaml_data, yaml_file, default_flow_style=False, sort_keys=False)

print(f"Metadata YAML file created: {output_path}")
