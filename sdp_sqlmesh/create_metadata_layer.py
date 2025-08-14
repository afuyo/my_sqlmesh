import os
import trino
import yaml
from config import config


# Function to fetch environment variables
def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)


# Get Trino configuration from SQLMesh config
trino_gateway = config.gateways["trino_gateway"]
trino_config = trino_gateway.connection

# Establish Trino connection using SQLMesh config
conn = trino.dbapi.connect(
    host=trino_config.host,
    port=trino_config.port,
    user=trino_config.user,
    catalog=trino_config.catalog,
    schema="information_schema",
    http_scheme=trino_config.http_scheme,
    auth=trino.auth.BasicAuthentication(trino_config.user, trino_config.password),
)


query = f"""
SELECT table_catalog, table_schema, table_name, column_name, data_type
 FROM {trino_config.catalog}.information_schema.columns
 WHERE table_name like ('enr_%')
 and table_schema in ('activity','agreement','claim','finance','marketing','party','physical_object','place','role_and_relationship')

 union all
 SELECT table_catalog, table_schema, table_name, column_name, data_type
 FROM {trino_config.catalog}.information_schema.columns
 WHERE  table_schema in ('sales','sales_affinity','sales_se')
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
