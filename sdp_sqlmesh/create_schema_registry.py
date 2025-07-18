import os
from metadatautils.schemaregistry import (
    parse_yaml_file,
    process_topics,
    write_to_yaml_file,
)


def main():
    yaml_folder = "infrastructure/raw/"
    yaml_files = [
        f for f in os.listdir(yaml_folder) if f.endswith(".yaml") or f.endswith(".yml")
    ]
    schema = []
    for yaml_file in yaml_files:
        print(os.path.join(yaml_folder, yaml_file))
        yaml_data = parse_yaml_file(os.path.join(yaml_folder, yaml_file))

        # Process topics to get schemas and collect them
        all_schemas = process_topics(yaml_data)
        schema.append(all_schemas)

        schema_where_records_exists = [item for item in all_schemas if item["records"]]

        # Write schemas to a file
        # define output directory
        output_dir = "metadata/schemas/"

        base_name = os.path.splitext(yaml_file)[0]
        output_file = os.path.join(output_dir, f"schemas_{base_name}.yaml")
        write_to_yaml_file(schema_where_records_exists, output_file)
        print(f"YAML output has been written to '{output_file}'.")
    schema_where_records_exists = [
        item for sublist in schema for item in sublist if item["records"]
    ]

    # Write all collected schemas to a single YAML file
    output_file = "schema_registry.yaml"
    write_to_yaml_file(schema_where_records_exists, output_file)
    print(f"YAML output has been written to '{output_file}'.")


if __name__ == "__main__":
    main()
