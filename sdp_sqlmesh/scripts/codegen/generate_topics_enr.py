import yaml
from pathlib import Path
import os
from textwrap import dedent
import pandas as pd
from utils import get_args


# Constants for the path to the YAML file and the record name
YAML_FILE_PATH = "schema_registry.yaml"
RECORD_NAME = "data"
# CSV_PATH = 'rhs_topics.csv'


def load_yaml(file_path):
    with open(file_path, "r") as file:
        return yaml.safe_load(file)


def is_nested_map(topic_name, column_name):
    # Load the YAML file
    data = load_yaml(YAML_FILE_PATH)

    # Find the schema that matches the topic_name
    schema = next(
        (schema for schema in data["schemas"] if schema["name"] == topic_name), None
    )
    if not schema:
        raise Exception(f"Schema for topic '{topic_name}' not found.")

    # Find the record that matches the RECORD_NAME
    record = next(
        (rec for rec in schema["records"] if rec["record"] == RECORD_NAME), None
    )
    if not record:
        raise Exception(f"Record '{RECORD_NAME}' not found in schema '{topic_name}'.")

    # Find the column in the record
    columns = record["columns"]
    if column_name not in columns:
        raise Exception(
            f"Column '{column_name}' not found in record '{RECORD_NAME}' of schema '{topic_name}'."
        )

    column = columns[column_name]

    # Check if the column is a scalar type
    if isinstance(column, str):
        raise Exception(f"Column '{column_name}' is a scalar type: {column}.")

    # Check if the column is a simple MAP type
    if isinstance(column, dict) and column.get("type") == "MAP":
        nested_columns = column.get("columns", {})
        if len(nested_columns) == 1 and "value" in nested_columns:
            return False  # Simple MAP type
        else:
            return True  # Nested MAP type

    raise Exception(f"Column '{column_name}' is not a recognized type.")


def get_cast_statement(topic_name, column_name):
    if is_nested_map(topic_name, column_name):
        return """cast(json_parse(@unpack_json) as map(varchar,json)) as @unpack_json"""
    else:
        return """ cast(json_parse(bj) as map(varchar,varchar)) as @column_as_map"""


def get_macro_variables(column_name, business_key, topic_name):
    return f"""
@DEF(bk,ARRAY{business_key});
@DEF(unpack_json, {column_name});
@DEF(kafka_topic, {topic_name});
@DEF(column_as_map, {column_name}_map);
"""


def get_with_statement(cast_statment, column_name, source_table):
    return f"""
with base as (
    select
      @EACH(@bk, x->x as x),
       {cast_statment},
       operation as operation,
        kafka_key,
        kafka_offset,
        kafka_partition,
        kafka_timestamp,
        kafka_topic

    from {source_table}
),"""


def get_select_columns(select_columns):
    if pd.isna(select_columns) or select_columns == "":
        return None
    return f"""
@DEF(select_columns, ARRAY{select_columns});
"""


def get_unnested_map(topic_name, column_name):
    if is_nested_map(topic_name, column_name):
        return """
unnested_map as (
    select
        @EACH(@bk, x->x as x),
        @unpack_json,
        key AS index,
        cast(value as map(varchar, varchar)) AS @column_as_map,
        operation,
        kafka_key,
        kafka_offset,
        kafka_partition,
        kafka_timestamp,
        kafka_topic
    from base
    cross join unnest(@unpack_json) as t(key, value)
),"""
    else:
        return """
unnested_map as (
    select
        @EACH(@bk, x->x as x),
        @column_as_map,
        key AS index,
        value as bj,
        operation,
        kafka_key,
        kafka_offset,
        kafka_partition,
        kafka_timestamp,
        kafka_topic
    from base
    cross join unnest(@column_as_map) as t(key, value)
),"""


def get_renamed_statement(topic_name, column_name):
    if is_nested_map(topic_name, column_name):
        return """
renamed as (
    select
        @EACH(@bk, x->@rename_simple_types(@x,@kafka_topic)),
        @rename_complex_types(@unpack_json,@kafka_topic),

        operation,
        kafka_key,
        kafka_offset,
        kafka_partition,
        kafka_timestamp,
        kafka_topic,
        cast(
        from_unixtime(kafka_timestamp/1000)
        AS timestamp(6)
    ) AS meta_kafka_dts
    from unnested_map
)
"""
    else:
        return """
renamed as (
    select

        @EACH(@bk, x->@rename_simple_types(@x,@kafka_topic)),
        @rename_simple_types(@unpack_json,@kafka_topic),
        index,
        operation,
        kafka_key,
        kafka_offset,
        kafka_partition,
        kafka_timestamp,
        kafka_topic,
        cast(
        from_unixtime(kafka_timestamp/1000)
        AS timestamp(6)
    ) AS meta_kafka_dts
    from unnested_map
)"""


def generate_complex(
    kafka_topic,
    file_id,
    unpack_column,
    business_key,
    select_columns,
    start,
    ehs_model_path,
    domain,
    source_table,
):
    model_name = f"enr_{file_id}_{unpack_column}"
    print(model_name)
    ehs_model_file = Path(
        os.path.join(ehs_model_path, f"enr_{file_id}_{unpack_column}.sql")
    )
    incremental_model_decorator = f"""
/* This file has been autogenerated by {Path(__file__).name} */
MODEL (
name {domain}.{model_name},
kind INCREMENTAL_BY_TIME_RANGE(
time_column meta_kafka_dts,
batch_size 30
),
tags {domain}_raw_ehs,
start '{start}',
cron '@daily',
partitioned_by DAY(meta_kafka_dts)
);
"""
    macro_variables = get_macro_variables(unpack_column, business_key, kafka_topic)
    select_columns = get_select_columns(
        select_columns
    )  # This is not used in the code, need to figure out how to add it.
    cast_statement = get_cast_statement(kafka_topic, unpack_column)
    with_statement = get_with_statement(cast_statement, unpack_column, source_table)
    unnested_map = get_unnested_map(kafka_topic, unpack_column)
    renamed_statement = get_renamed_statement(kafka_topic, unpack_column)
    ehs_topics_model = f"""
    {incremental_model_decorator}
    {macro_variables}
    {with_statement}
    {unnested_map}
    {renamed_statement}
select *
from renamed
where
meta_kafka_dts
between
@start_dt
and
@end_dt
    """

    return ehs_topics_model, ehs_model_file


def generate_simple(file_id, ehs_model_path, domain, source_table):
    model_name = f"enr_{file_id}"
    print(model_name)
    ehs_model_file = Path(os.path.join(ehs_model_path, f"enr_{file_id}.sql"))
    ehs_topics_model = f"""
/* This file has been autogenerated by {Path(__file__).name} */
MODEL (
name {domain}.{model_name},
kind VIEW
);

select *
from {source_table}
"""

    return ehs_topics_model, ehs_model_file


def generate_ehs_topics(domain):
    CSV_PATH = os.path.join(
        "sdp_sqlmesh/scripts/codegen/metadata", domain, "rhs_topics.csv"
    )
    topic_names = pd.read_csv(CSV_PATH, dtype={"batch_size": str})
    ehs_model_path = os.path.join("sdp_sqlmesh/models", domain, "ehs")

    for _, row in topic_names.iterrows():
        kafka_topic = row["kafka_topic"]
        file_id = row["file_id"]
        unpack_column = row["unpack_column"]
        business_key = row["business_key"]
        select_columns = row["select_columns"]
        start = row["start"]
        is_complex_type = row["is_complex_type"]
        source_table = f"w41.{domain}.rhs_{file_id}"

        if is_complex_type == "Y":
            # Skip rows where unpack_column is empty or NaN
            if pd.isna(unpack_column) or unpack_column == "":
                continue
            ehs_topics_model, ehs_model_file = generate_complex(
                kafka_topic,
                file_id,
                unpack_column,
                business_key,
                select_columns,
                start,
                ehs_model_path,
                domain,
                source_table,
            )
        else:
            ehs_topics_model, ehs_model_file = generate_simple(
                file_id, ehs_model_path, domain, source_table
            )

        with ehs_model_file.open("w") as f:
            f.write(dedent(ehs_topics_model).lstrip())

    return ehs_topics_model


def main():
    args = get_args()

    generate_ehs_topics(args.domain)


if __name__ == "__main__":
    main()
