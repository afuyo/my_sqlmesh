import pandas as pd
import os
import argparse

def generate_graphql_queries(csv_file_path, output_path):
    # Read the CSV file
    df = pd.read_csv(csv_file_path)

    # Exclude rows where 'acord_entityproperties' is NaN
    df = df.dropna(subset=['acord_entityproperties'])

    # Get unique acord_entitynames
    unique_entitynames = df['acord_entityname'].unique()

    for entityname in unique_entitynames:
        # Filter rows by acord_entityname
        filtered_df = df[df['acord_entityname'] == entityname]

        # Get distinct values of acord_entityproperties and format them
        properties = sorted(filtered_df['acord_entityproperties'].drop_duplicates())
        formatted_properties = [prop[0].lower() + prop[1:] for prop in properties]
        #(where: {_and: [{txMetaSource: {_eq: "TOSCA"}}, {txMetaChange: {_neq: "Delete"}}]})
        # Format the properties into a GraphQL query
        graphql_query = f"{{\n  {entityname}(where:{{id:{{_eq:\"TOSCA.AC|VAID:15651456039406186385|15651454229851851153\"}}}})\n  {{\n"
        graphql_query += "\n".join(f"    {prop}" for prop in formatted_properties)
        graphql_query += "\n  }\n}"

        # Write the query to a file
        output_file_path = os.path.join(output_path, f"{entityname}.graphql")
        with open(output_file_path, 'w') as file:
            file.write(graphql_query)

def main():
    # Set up argument parsing
    parser = argparse.ArgumentParser(description='Generate GraphQL queries from CSV data.')
    parser.add_argument('csv_file_path', type=str, help='Path to the CSV file')
    parser.add_argument('output_path', type=str, help='Path to the output directory')

    # Parse arguments
    args = parser.parse_args()

    # Call the function with the parsed arguments
    generate_graphql_queries(args.csv_file_path, args.output_path)

if __name__ == "__main__":
    main()
