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


"""
The query extracts the base timestamp (year through second) and then computes a three-digit millisecond component by taking the microsecond portion modulo 1000,
ensuring each timestamp remains unique. For example, if you cast the strings '20240229210206347829' and '20240229210206347016' directly in Trino,
both become '2024-02-29 21:02:06.347' due to Trino’s millisecond precision support, but using the modulo approach they convert to '2024-02-29 21:02:06.829' and '2024-02-29 21:02:06.016',
respectively, preserving uniqueness.
"""


@macro()
def parse_unique_tosca_ts(evaluator, time_column, as_column_name="meta_load_dts"):
    return f"""CAST(
        substr({time_column}, 1, 4) || '-' ||      -- Year
        substr({time_column}, 5, 2) || '-' ||      -- Month
        substr({time_column}, 7, 2) || ' ' ||      -- Day
        substr({time_column}, 9, 2) || ':' ||      -- Hour
        substr({time_column}, 11, 2) || ':' ||     -- Minute
        substr({time_column}, 13, 2) || '.' ||     -- Second
        lpad(CAST(CAST(substr({time_column}, 15, 6) AS bigint) % 1000 AS varchar), 3, '0')
        AS timestamp(6)
 ) as {as_column_name}"""


@macro()
def parse_unique_rnd_tosca_ts(evaluator, time_column, as_column_name="meta_load_dts"):
    return f"""CAST(
        substr({time_column}, 1, 4) || '-' ||
        substr({time_column}, 5, 2) || '-' ||
        substr({time_column}, 7, 2) || ' ' ||
        substr({time_column}, 9, 2) || ':' ||
        substr({time_column}, 11, 2) || ':' ||
        substr({time_column}, 13, 2) || '.' ||
        lpad(
        CAST(
            (
                (CAST(substr({time_column}, 15, 6) AS bigint) % 1000) + CAST(floor(random() * 1000) AS bigint)
            ) % 1000 AS varchar
            ),
                3, '0'
            )
            AS timestamp(6)
 ) as {as_column_name}"""


@macro()
def parse_tosca_ts(evaluator, time_column, as_column_name="meta_load_dts"):
    return f"date_parse({time_column}, '%Y%m%d%H%i%s%f') as {as_column_name}"


@macro()
def parse_tosca_date(evaluator, time_column):
    return f"date_parse({time_column}, '%Y%m%d%H%i%s%f')"


# DEPRECATED: Use unpack_raw_record2 with a yaml_file argument instead.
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


@macro()
def unpack_raw_record2(
    evaluator, kafka_topic, record, yaml_file="schema_registry.yaml"
) -> str:
    """
    Unpack raw record from a Kafka topic and generate SQL select statements.

    Args:
        evaluator: The SQLMesh evaluator.
        kafka_topic: The Kafka topic name.
        record: The record to unpack.

    Returns:
        str: A list of SQL select statements.
    """

    record = record.this  # sqlglot.expressions.Literal to str
    yaml_file = (
        yaml_file.this if not isinstance(yaml_file, str) else yaml_file
    )  # Ensure yaml_file is a string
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


@macro()
def unpack_raw_record_plain(evaluator, kafka_topic, record) -> str:
    """
    Unpack raw record from a Kafka topic and generate plain SQL select statements.

    Args:
        evaluator: The SQLMesh evaluator.
        kafka_topic: The Kafka topic name.
        record: The record to unpack.

    Returns:
        str: A list of plain SQL select statements.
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
            select_statements.append(
                f"CAST({col_name} AS {col_types[0]}) AS {col_name}"
            )

    return select_statements
