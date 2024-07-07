from sqlmesh import macro
from datetime import datetime
import uuid
from sqlglot import exp
from sqlmesh.core.macros import macro
@macro()
def generate_invocation_id(evaluator,tableName):
     """
    Generates a unique invocation ID using UUID4.
    
    Returns:
        str: A unique identifier in string format.
    """
     invocation_id = f"""cast( to_hex(md5(to_utf8(concat('iceberg.dbo.{tableName}', '_', format_datetime(now(), 'yyyy-MM-dd HH:mm:ss.SSSSSS'))))) as VARCHAR )"""
     return invocation_id

@macro()
def generate_invocation_ts(evaluator):
    """
    Generates a timestamp for the current time formatted as 'yyyy-mm-dd hh:mm:ss'.
    
    Returns:
        str: A formatted timestamp as a string.
    """
    invocation_ts = "cast(format_datetime(now(), 'yyyy-MM-dd HH:mm:ss') as TIMESTAMP(6)) "
    return invocation_ts

@macro()
def generate_dedup_where_clause(evaluator, column_values):
    """
    Generates a WHERE clause for deduplication based on the specified column values.
    
    Args:
        column_values (list): The column values to use for deduplication.
        
    Returns:
        str: A WHERE clause for deduplication.
    """
    where_clause = " and ".join([f"dedup_at.{column} = dedup_sub.{column}" for column in column_values])
    return where_clause



@macro()
def prefix_columns(evaluator, model_name, prefix):
    prefix = prefix.name
    renamed_projections = []

    # The following converts `model_name`, which is a SQLGlot expression, into a lookup key,
    # assuming that it does not contain quotes. If it did, we would have to generate SQL for
    # each part of `model_name` separately and then concatenate these parts, because in that
    # case `model_name.sql()` would produce an invalid lookup key.
    """
    Generates a list of renamed column projections with the specified prefix.

    Args:
        model_name (str): The name of the model to prefix.
        prefix (str): The prefix to add to the column names.
    
    Returns:
        list: A list of renamed column projections.

    """

    model_name_sql = model_name.sql()
    
    excluded_columns = ['kafka_topic', 'kafka_partition', 'kafka_timestamp', 'kafka_key', 'kafka_offset']

    for name in evaluator.columns_to_types(model_name_sql):
        if name not in excluded_columns:
            new_name = prefix + name
            renamed_projections.append(exp.column(name).as_(new_name))

    return renamed_projections