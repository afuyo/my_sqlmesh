from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
)

select_columns_int_pol_product = get_select_columns("int_pol_product", "sales")


@model(name="sales.int_product_agreement", is_sql=True, kind="VIEW")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_pol_product = exp.select(*select_columns_int_pol_product).from_(
        "w41.sales.int_pol_product"
    )
    select_prepol_product = exp.select(*select_columns_int_pol_product).from_(
        "w41.sales.int_prepol_product"
    )
    ##Create a union all statement
    union_all_statement = exp.union(
        select_pol_product, select_prepol_product, distinct=False
    )

    return union_all_statement
