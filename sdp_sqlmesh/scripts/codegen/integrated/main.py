import argparse
import pandas as pd
from pathlib import Path
from metadatautils.yamlmodelgen import generate_sql, get_parsed_yaml
#from metadatautils.yamlmodelgen import *

PROJECT_PATH = Path(__file__).parent.parent.parent.parent.resolve()
print(PROJECT_PATH)
CODEGEN_PATH = PROJECT_PATH / "scripts" / "codegen"
METADATA_PATH = CODEGEN_PATH / "metadata"
assert (PROJECT_PATH / "config.yaml").exists()

def generate_model(row): 
    integrated_model_directory = row['integrated_model_directory']
    model_name= 'int_' + row['model_name']
    integrated_model_path = integrated_model_directory + model_name+'.py'
    domain = row['domain']
    yaml_path = Path(METADATA_PATH/row['yaml_path'])
    parsed_yaml = get_parsed_yaml(yaml_path)
    sqlmesh_model = generate_sql(parsed_yaml)
    print(sqlmesh_model)
     
    import_packages = f"""
from typing import Union    
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from itertools import permutations
from metadatautils.modelmetadata import get_select_columns,get_select_column_no_dts,generate_greatest_meta_load_dts,get_cte_query
"""

    integrated_model_decorator = f"""
@model(
    name='{domain}.{model_name}',
    is_sql=True,
    kind="FULL"
)
"""
   
    integrated_model = f"""{import_packages}
{integrated_model_decorator}
{sqlmesh_model}
"""
     
    with open(integrated_model_path, 'w') as file:
        file.write(integrated_model)

def main():
    parser = argparse.ArgumentParser(description="Generate models from CSV input.")
    parser.add_argument('csv_file', type=str, help='Path to the CSV file')
    args = parser.parse_args()

    # Read the CSV file
    print(Path(PROJECT_PATH/args.csv_file))
    df = pd.read_csv(Path(PROJECT_PATH/args.csv_file))

    # Loop over each row in the CSV file
    for _, row in df.iterrows():
        generate_model(row)

if __name__ == "__main__":
    main()
