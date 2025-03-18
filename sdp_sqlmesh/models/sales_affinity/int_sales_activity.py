from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
)

select_sales_activity_stream = get_select_columns(
    "int_productagreement_migrated_stream", "sales_affinity"
)


@model(name="sales_affinity.int_sales_activity", is_sql=True, kind="VIEW")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_migrated_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_migrated_stream"
    )
    select_newsales_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_newsales_stream"
    )
    select_inforce_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_inforce_stream"
    )
    select_policychange_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_policychange_stream"
    )
    select_renewedsales_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_renewedsales_stream"
    )
    select_cancelled_stream = exp.select(*select_sales_activity_stream).from_(
        "sales_affinity.int_productagreement_cancelled_stream"
    )

    ##Create a union all statement
    union_all_statement = exp.union(
        select_migrated_stream,
        select_newsales_stream,
        select_inforce_stream,
        select_policychange_stream,
        select_renewedsales_stream,
        select_cancelled_stream,
        distinct=False,
    )

    return union_all_statement
