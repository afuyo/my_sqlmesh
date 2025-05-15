from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
)


select_columns_enr_coveragespecification = get_select_columns(
    "enr_coveragespecification", "sales_se", reduced=True
)
select_columns_enr_coveragespecification_no_dts = get_select_column_no_dts(
    "enr_coveragespecification", "sales_se", reduced=True
)
select_columns_enr_productassociation = get_select_columns(
    "enr_productassociation", "sales_se", reduced=True
)
select_columns_enr_productassociation_no_dts = get_select_column_no_dts(
    "enr_productassociation", "sales_se", reduced=True
)
select_columns_enr_productspecification = get_select_columns(
    "enr_productspecification", "sales_se", reduced=True
)
select_columns_enr_productspecification_no_dts = get_select_column_no_dts(
    "enr_productspecification", "sales_se", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "enr_coveragespecification",
        "enr_productassociation",
        "enr_productspecification",
    ],
    "sales_se",
)


@model(name="sales_se.int_object_sol", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_coveragespecification_query = get_cte_query(
        "enr_coveragespecification", select_columns_enr_coveragespecification, "1=1"
    )
    cte_enr_productassociation_query = get_cte_query(
        "enr_productassociation", select_columns_enr_productassociation, "1=1"
    )
    cte_enr_productspecification_query = get_cte_query(
        "enr_productspecification", select_columns_enr_productspecification, "1=1"
    )
    return (
        exp.select()
        .with_("enr_coveragespecification", cte_enr_coveragespecification_query)
        .with_("enr_productassociation", cte_enr_productassociation_query)
        .with_("enr_productspecification", cte_enr_productspecification_query)
        .select(*select_columns_enr_coveragespecification_no_dts)
        .select(*select_columns_enr_productassociation_no_dts)
        .select(*select_columns_enr_productspecification_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_coveragespecification")
        .join(
            "enr_productassociation",
            on="enr_coveragespecification.coveragespecification_id = enr_productassociation.productassociation_coveragespecification_associatedproductspecificationbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_productspecification",
            on="enr_productassociation.productassociation_productspecification_includingproductspecificationbaseid = enr_productspecification.productspecification_id",
            join_type="LEFT",
        )
        .where(
            "enr_coveragespecification.coveragespecification_txmetasource = 'SOL' AND enr_coveragespecification.coveragespecification_txmetachange = 'UpsertReplace' AND enr_productassociation.productassociation_txmetasource = 'SOL' AND  enr_productspecification.productspecification_txmetasource = 'SOL'"
        )
    )
