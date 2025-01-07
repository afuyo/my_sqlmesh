from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
)

select_sales_activity_stream = get_select_columns(
    "int_productagreement_abandoned_stream", "sales"
)


@model(name="sales.int_sales_activity", is_sql=True, kind="VIEW")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_abandoned_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_abandoned_stream"
    )
    select_inforce_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_inforce_stream"
    )
    select_offer_cancelled_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_offer_cancelled_stream"
    )
    select_offered_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_offered_stream"
    )
    select_policy_cancelled_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_policy_cancelled_stream"
    )
    select_policy_quoted_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_quoted_stream"
    )
    select_policy_rejected_stream = exp.select(*select_sales_activity_stream).from_(
        "w41.sales.int_productagreement_rejected_stream"
    )

    ##Create a union all statement
    union_all_statement = exp.union(
        select_abandoned_stream,
        select_inforce_stream,
        select_offer_cancelled_stream,
        select_offered_stream,
        select_policy_cancelled_stream,
        select_policy_quoted_stream,
        select_policy_rejected_stream,
        distinct=False,
    )

    return union_all_statement
