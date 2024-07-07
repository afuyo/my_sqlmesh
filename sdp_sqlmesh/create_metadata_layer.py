import os
import trino
import yaml
import re

# Function to load environment variables from the config file
def load_config(config_path):
    with open(config_path, 'r') as file:
        config = yaml.safe_load(file)
    return config

def load_config_with_env_vars(config_path):
    # Read the YAML file content
    with open(config_path, 'r') as file:
        config_content = file.read()
    
    # Find all placeholders for environment variables
    placeholders = re.findall(r'\{\{\s*env_var\(\'(.*?)\'\)\s*\}\}', config_content)
    
    # Replace each placeholder with the corresponding environment variable value
    for var in placeholders:
        env_value = os.getenv(var, f'NOT_SET_{var}')
        config_content = config_content.replace(f"{{{{ env_var('{var}') }}}}", env_value)
    
    # Parse the modified string with YAML
    config = yaml.safe_load(config_content)
    
    return config
# Function to fetch environment variables
def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)

# Load configuration
config_path = 'config.yaml'
config = load_config_with_env_vars(config_path)
trino_config = config['gateways']['trino_gateway']['connection']

# Establish Trino connection
conn = trino.dbapi.connect(
    host=get_env_var('TRINO_URL'),
    port=trino_config['port'],
    user=get_env_var('scoped_db_user'),
    catalog=trino_config['catalog'],
    schema='information_schema',
    http_scheme=trino_config['http_scheme'],
    auth=trino.auth.BasicAuthentication(
        get_env_var('scoped_db_user'),
        get_env_var('scoped_db_pass')
    )
)

# Execute the query
query = """
SELECT table_catalog, table_schema, table_name, column_name, data_type
FROM iceberg.information_schema.columns
WHERE table_schema = 'sdp' AND table_name in ('enr_premium','enr_partyroleinagreement','enr_group','enr_groupmember','enr_partyname')

"""

cur = conn.cursor()
cur.execute(query)
rows = cur.fetchall()

# Process the results into the desired format
metadata = {}
for row in rows:
    catalog, schema, table, column, data_type = row
    #table_key = f'"{catalog}"."{schema}"."{table}"'
    table_key = f'{table}'
    if table_key not in metadata:
        metadata[table_key] = {}
    metadata[table_key][column] = data_type.upper()

# Create YAML structure
yaml_data = []
for table, columns in metadata.items():
     table_dict = {'name': table, 'columns': columns}
     yaml_data.append(table_dict)

print(yaml_data)
# Write to YAML file
output_path = 'metadata-layer.yaml'
with open(output_path, 'w') as yaml_file:
    yaml.dump(yaml_data, yaml_file, default_flow_style=False, sort_keys=False)

print(f'Metadata YAML file created: {output_path}')
