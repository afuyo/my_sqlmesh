from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
)


@model(name="sales_affinity.int_insuranceagreement", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_insuranceagreement = get_select_columns(
        "enr_insuranceagreement", "sales_affinity"
    )
    select_columns_enr_insuranceagreement_no_dts = get_select_column_no_dts(
        "enr_insuranceagreement", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_insuranceagreement"], "sales_affinity"
    )
    cte_enr_insuranceagreement_query = get_cte_query(
        "enr_insuranceagreement", select_columns_enr_insuranceagreement
    )
    return (
        exp.select()
        .with_("enr_insuranceagreement", cte_enr_insuranceagreement_query)
        .select(*select_columns_enr_insuranceagreement_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_insuranceagreement")
        .where(
            "enr_insuranceagreement.insuranceagreement_txmetasource = 'GWAFF' AND enr_insuranceagreement.insuranceagreement_txmetachange = 'UpsertReplace'"
        )
    )
