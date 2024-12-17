from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata import (
    get_select_columns,
)


@model(name="sales.int_product_agreement", is_sql=True, kind="VIEW")

# Not supported in 3.9
def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
    # def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_int_pol_product = get_select_columns("int_pol_product", "sales")
    # select_columns_int_prepol_product = get_select_columns(
    #    "int_prepol_product", "sales"
    # )

    # cte_int_pol_product_query = get_cte_query(
    #    "int_pol_product",
    #    select_columns_int_pol_product,
    #    "insuranceagreement_txmetasource = 'TOSCA'",
    # )
    # cte_int_prepol_product_query = get_cte_query(
    #    "int_prepol_product",
    #    select_columns_int_prepol_product,
    #    "insuranceagreement_txmetasource = 'TOSCA'",
    # )
    select_pol_product = exp.select(*select_columns_int_pol_product).from_(
        "w41.sales.int_pol_product"
    )
    select_prepol_product = exp.select(*select_columns_int_pol_product).from_(
        "w41.sales.int_prepol_product"
    )

    return exp.union(select_pol_product, select_prepol_product, distinct=False)
