import csv
import json
import argparse
from pathlib import Path

PROJECT_PATH = Path(__file__).parent.parent.parent.resolve()
CODEGEN_PATH = PROJECT_PATH / "scripts" / "codegen"

assert (PROJECT_PATH / "dbt_project.yml").exists()

def csv_to_json(csv_file_path, json_file_path):
    data = {}
    try:
        with open(csv_file_path, mode='r', encoding='utf-8') as file:
            csv_reader = csv.DictReader(file)
            for row in csv_reader:
                tab_name = row['tab_name']
                function = row['function']
                arguments = row['arguments'].strip("[]").split(", ") if row['arguments'] else []
                alias = row['alias']

                # Initialize table if not present
                if tab_name not in data:
                    data[tab_name] = {}

                # Add function data
                data[tab_name][function] = {
                    'function': function,
                    'arguments': arguments,
                    'alias': alias
                }

        with open(json_file_path, 'w', encoding='utf-8') as json_file:
            json.dump(data, json_file, indent=4)

        print(f"JSON file created successfully at {json_file_path}")

    except Exception as e:
        print(f"An error occurred: {e}")

def main():
    parser = argparse.ArgumentParser(description='Convert CSV to JSON for metadata.')
    parser.add_argument('csv_path', type=str, help='Path to the input CSV file')
    parser.add_argument('json_path', type=str, help='Path for the output JSON file')

    args = parser.parse_args()

    csv_to_json(args.csv_path, args.json_path)

if __name__ == "__main__":
    main()