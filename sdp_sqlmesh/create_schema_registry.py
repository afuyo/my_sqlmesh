from metadatautils.schemaregistry import (
    parse_yaml_file,
    process_topics,
    write_to_yaml_file,
)


def main():
    yaml_file = "sdp/Config.yaml"  # Path to your YAML file
    yaml_data = parse_yaml_file(yaml_file)

    # Process topics to get schemas and collect them
    all_schemas = process_topics(yaml_data)

    # Write all collected schemas to a single YAML file
    output_file = "schema_registry.yaml"
    write_to_yaml_file(all_schemas, output_file)
    print(f"YAML output has been written to '{output_file}'.")


if __name__ == "__main__":
    main()
