from sqlmesh import macro
from metadatautils.schemaregistry import parse_yaml_file, extract_columns

SCHEMA_REGISTRY_YAML = "schema_registry.yaml"
DATAOBJECTMAPPINGS = parse_yaml_file("sdp_sqlmesh/tosca_metadata.yaml")


# DEPRECATED: Use getSchemaRegistryColumns2 instead
@macro()
def rename_simple_types(evaluator, column_name, kafka_topic) -> str:
    """
    This macro is used to rename the raw columns based on the metadata file DATAOBJECTMAPPINGS
    It handles scalars and simple MAP types
    """
    raw_columns_with_types = getSchemaRegistryColumns(
        str(column_name), str(kafka_topic)
    )

    return get_simple_type_column_statements(raw_columns_with_types, str(kafka_topic))


@macro()
def rename_simple_types2(
    evaluator,
    column_name,
    kafka_topic,
    schema_registry_yaml="schema_registry.yaml",
    mappings_file="sdp_sqlmesh/tosca_metadata.yaml",
) -> str:
    """
    This macro is used to rename the raw columns based on the metadata file DATAOBJECTMAPPINGS
    It handles scalars and simple MAP types
    """
    schema_registry_yaml = (
        schema_registry_yaml.this
        if not isinstance(schema_registry_yaml, str)
        else schema_registry_yaml
    )  # Ensure yaml_file is a string
    mappings_file = (
        mappings_file.this if not isinstance(mappings_file, str) else mappings_file
    )
    raw_columns_with_types = getSchemaRegistryColumns2(
        str(column_name), str(kafka_topic), str(schema_registry_yaml)
    )

    return get_simple_type_column_statements2(
        raw_columns_with_types, str(kafka_topic), mappings_file
    )


@macro()
def rename_complex_types(evaluator, column_name, kafka_topic) -> str:
    """
    This handles comoplex MAP types and nested columns
    """
    raw_columns_with_types = getSchemaRegistryColumns(
        str(column_name), str(kafka_topic)
    )

    return get_complex_type_column_statements(raw_columns_with_types, str(kafka_topic))


@macro()
def gen_surrogate_key(evaluator, column_list: list):
    """
    Generates a SQL snippet that computes a hash64 by concatenating the given columns.

    The generated SQL will be of the form:
    from_big_endian_64(xxhash64(cast(CONCAT_WS('||',col1,col2,...,colN)as VARBINARY)))

    Args:
        column_list: A list of column names to be included in the surrogate key.

    Example:
    - gen_surrogate_key(['col1', 'col2', 'col3'])
    - In a SQLMesh model : select @gen_surrogate_key([polvarident,t1_1]) as surrogate_key



    Returns:
        A SQL string.
    """
    flattened_columns = []
    for column in column_list:
        flattened_columns.append(str(column))

    columns_expr = ",".join(flattened_columns)
    return f"from_big_endian_64(xxhash64(cast(CONCAT_WS('||',{columns_expr})as VARBINARY)))"


# DEPRECATED: Use unpack_raw_record2 instead
def get_simple_type_column_statements(columns_dict, kafka_topic):
    # Extract the single key-value pair from the dictionary

    col_name, col_types = next(iter(columns_dict.items()))

    if col_types[0] == "MAP":
        nested_columns = col_types[1:]
        if len(nested_columns) == 1 and isinstance(nested_columns[0], str):
            # Simple MAP type
            nested_col_type = nested_columns[0]
            select_statement = f"element_at({col_name}_map,index)::{nested_col_type} as {get_column_data_object_mappings(col_name,kafka_topic)}"
        else:
            # Complex MAP type - raise an exception
            raise Exception(f"Nested columns are not supported: {nested_columns}")
    else:
        # Simple type
        select_statement = f"{col_name}::{col_types[0]} AS {get_column_data_object_mappings(col_name,kafka_topic)}"

    return select_statement


def get_simple_type_column_statements2(columns_dict, kafka_topic, mappings_file):
    # Extract the single key-value pair from the dictionary

    col_name, col_types = next(iter(columns_dict.items()))

    if col_types[0] == "MAP":
        nested_columns = col_types[1:]
        if len(nested_columns) == 1 and isinstance(nested_columns[0], str):
            # Simple MAP type
            nested_col_type = nested_columns[0]
            select_statement = f"element_at({col_name}_map,index)::{nested_col_type} as {get_column_data_object_mappings2(col_name,kafka_topic,mappings_file)}"
        else:
            # Complex MAP type - raise an exception
            raise Exception(f"Nested columns are not supported: {nested_columns}")
    else:
        # Simple type
        select_statement = f"{col_name}::{col_types[0]} AS {get_column_data_object_mappings2(col_name,kafka_topic,mappings_file)}"

    return select_statement


def get_complex_type_column_statements(columns_dict, kafka_topic):
    select_statements = []
    for col_name, col_types in columns_dict.items():
        if col_types[0] == "MAP":
            nested_columns = col_types[1:]
            if len(nested_columns) == 1 and isinstance(nested_columns[0], str):
                # Simple MAP type
                raise Exception(
                    f"Simple columns types are not supported: {nested_columns}"
                )
                # select_statements.append(
                #   f"element_at({col_name}_map,index) as {get_column_data_object_mappings(col_name,kafka_topic)}"
            # )

            else:
                # Complex MAP type
                for nested_col in nested_columns:
                    if isinstance(nested_col, dict):
                        # Recursively process nested columns
                        # select_statements.extend(process_columns2(nested_col))
                        nested_col_name = list(nested_col.keys())[0]
                        nested_col_type = nested_col[nested_col_name][0]
                        select_statements.append(
                            f"element_at({col_name}_map,'{nested_col_name}')::{nested_col_type} as {get_column_data_object_mappings(nested_col_name,kafka_topic)}"
                        )
        else:
            # Simple type
            raise Exception(f"Simple columns types are not supported: {col_name}")
            # select_statements.append(
            #   f"{col_name}::{col_types[0]} AS {get_column_data_object_mappings(col_name,kafka_topic)}"
            # )

    return select_statements


# DEPRECATED: Use get_column_data_object_mappings2 instead
def get_column_data_object_mappings(column_name, kafka_topic):
    file_name = extract_file_name(kafka_topic)

    mappings = process_data_object_mappings(DATAOBJECTMAPPINGS, file_name)

    for key, value in mappings.items():
        if column_name in value:
            return value[column_name]
        else:
            return column_name


def get_column_data_object_mappings2(column_name, kafka_topic, mappings_file):
    file_name = extract_file_name(kafka_topic)
    dataObjectMappings = parse_yaml_file(mappings_file)
    mappings = process_data_object_mappings(dataObjectMappings, file_name)

    for key, value in mappings.items():
        if column_name in value:
            return value[column_name]
        else:
            return column_name


def extract_file_name(kafka_topic):
    # Split the kafka_topic string by '.'
    parts = kafka_topic.split(".")
    # The last part is the file name
    file_name = parts[-1]
    return file_name


def process_data_object_mappings(yaml_data, source_name):
    # Initialize the result dictionary
    result = {}

    # Iterate through the dataObjectMappings to find the specified sourceDataObjects name
    for item in yaml_data["dataObjectMappings"]:
        for source in item["sourceDataObjects"]:
            if source["name"] == source_name:
                target_name = item["targetDataObject"]["name"]
                mappings = {}

                # Iterate through dataItemMappings to build the source-to-target mappings
                for mapping in item["dataItemMappings"]:
                    source_item_name = mapping["sourceDataItems"][0]["name"]
                    target_item_name = mapping["targetDataItem"]["name"]

                    mappings[source_item_name] = target_item_name
                # Add the mappings to the result dictionary
                result[target_name] = mappings

    return result


# DEPRECATED: Use getSchemaRegistryColumns2 instead
def getSchemaRegistryColumns(column_name, kafka_topic):
    record = "data"  # sqlglot.expressions.Literal to str
    schema_yaml_data = parse_yaml_file(SCHEMA_REGISTRY_YAML)
    columns = _tuple_to_dict(extract_columns(schema_yaml_data, kafka_topic, record))[
        kafka_topic
    ]

    # Find and return the dictionary for the specified column name
    for column in columns:
        if column_name in column:
            return {column_name: column[column_name]}


def getSchemaRegistryColumns2(column_name, kafka_topic, schema_registry_yaml):
    record = "data"  # sqlglot.expressions.Literal to str
    schema_yaml_data = parse_yaml_file(schema_registry_yaml)
    columns = _tuple_to_dict(extract_columns(schema_yaml_data, kafka_topic, record))[
        kafka_topic
    ]

    # Find and return the dictionary for the specified column name
    for column in columns:
        if column_name in column:
            return {column_name: column[column_name]}


def _tuple_to_dict(columns_tuple):
    columns_list, topic_name = columns_tuple
    return {topic_name: columns_list}
