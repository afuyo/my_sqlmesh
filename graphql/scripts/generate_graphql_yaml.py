import pandas as pd
import os
import argparse
import yaml

def generate_yaml_with_graphql(csv_file_path, output_path):
    df = pd.read_csv(csv_file_path)

    # Get unique acord_entitynames
    unique_entitynames = df['acord_entityname'].unique()

    for entityname in  unique_entitynames:
        # Filter rows by acord_entityname
        filtered_df = df[df['acord_entityname'] == entityname]

        # Get distinct values of acord_entityproperties and format them
        properties = filtered_df['acord_entityproperties'].drop_duplicates()
        formatted_properties = [prop[0].lower() + prop[1:] for prop in properties]

        # Format the properties into a GraphQL query
        graphql_query = "{  " + entityname + "(where:{id:{_eq:\"TOSCA.AC|VAID:15651456039406186385|15651454229851851153\"}})  {"
        graphql_query += " ".join(f"    {prop}" for prop in formatted_properties)
        graphql_query += "  } }"

        # Create YAML content
        yaml_content = {
            "apiVersion": "subscription.tryg.com/v1alpha1",
            "kind": "T360Subscription",
            "metadata": {
                "name": entityname.lower()
            },
            "spec": {
                "gql": graphql_query,
                "mode": "versioned"
            }
        }

        # Write the YAML content to a file
        output_file_path = os.path.join(output_path, f"{entityname.lower()}.yaml")
        with open(output_file_path, 'w') as file:
            yaml.dump(yaml_content, file, default_flow_style=False, sort_keys=False)


def main():
    # Set up argument parsing
    parser = argparse.ArgumentParser(description='Generate YAML files with GraphQL queries from CSV data.')
    parser.add_argument('csv_file_path', type=str, help='Path to the CSV file')
   # parser.add_argument('entitynames', type=str, nargs='+', help='List of acord_entityname values')
    parser.add_argument('output_path', type=str, help='Path to the output directory')

    # Parse arguments
    args = parser.parse_args()

    # Call the function with the parsed arguments
    generate_yaml_with_graphql(args.csv_file_path, args.output_path)

if __name__ == "__main__":
    main()
