from sqlmesh import macro
from metadatautils.schemaregistry import parse_yaml_file, extract_columns


def _tuple_to_dict(columns_tuple) -> dict:
    """
    Convert a tuple of columns and topic name to a dictionary.

    Args:
        columns_tuple (tuple): A tuple containing a list of columns and a topic name.

    Returns:
        dict: A dictionary with the topic name as the key and the list of columns as the value.
    """
    columns_list, topic_name = columns_tuple
    return {topic_name: columns_list}


@macro()
def unpack_raw_record(evaluator, kafka_topic, record) -> str:
    """
    Unpack raw record from a Kafka topic and generate SQL select statements.

    Args:
        evaluator: The SQLMesh evaluator.
        kafka_topic: The Kafka topic name.
        record: The record to unpack.

    Returns:
        str: A list of SQL select statements.
    """

    yaml_file = "schema_registry.yaml"
    record = record.this  # sqlglot.expressions.Literal to str
    kafka_topic = kafka_topic.this  # sqlglot.expressions.Literal to str
    schema_yaml_data = parse_yaml_file(yaml_file)
    columns = _tuple_to_dict(extract_columns(schema_yaml_data, kafka_topic, record))[
        kafka_topic
    ]

    select_statements = []

    for column in columns:
        for col_name, col_types in column.items():
            if col_types[0] == "MAP":
                if isinstance(col_types[1], str):
                    # Simple MAP type
                    select_statements.append(
                        f"json_query({record}, 'lax $.{col_name}')::{col_types[1]} AS {col_name}"
                    )

                else:
                    # Complex MAP type
                    select_statements.append(
                        f"json_query({record}, 'lax $.{col_name}') AS {col_name}"
                    )

            else:
                # Generate SQL expression for simple types
                select_statements.append(
                    f"json_extract_scalar({record}, '$.{col_name}')::{col_types[0]} AS {col_name}"
                )

    return select_statements
