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


@model(name="sales_se.int_insuranceagreement", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_insuranceagreement = get_select_columns(
        "enr_insuranceagreement", "sales_se"
    )
    select_columns_enr_insuranceagreement_no_dts = get_select_column_no_dts(
        "enr_insuranceagreement", "sales_se"
    )
    select_columns_enr_insuranceagreementstatus = get_select_columns(
        "enr_insuranceagreementstatus", "sales_se"
    )
    select_columns_enr_insuranceagreementstatus_no_dts = get_select_column_no_dts(
        "enr_insuranceagreementstatus", "sales_se"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_insuranceagreement", "enr_insuranceagreementstatus"], "sales_se"
    )
    cte_enr_insuranceagreement_query = get_cte_query(
        "enr_insuranceagreement", select_columns_enr_insuranceagreement
    )
    cte_enr_insuranceagreementstatus_query = get_cte_query(
        "enr_insuranceagreementstatus",
        select_columns_enr_insuranceagreementstatus,
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_insuranceagreement", cte_enr_insuranceagreement_query)
        .with_("enr_insuranceagreementstatus", cte_enr_insuranceagreementstatus_query)
        .select(*select_columns_enr_insuranceagreement_no_dts)
        .select(*select_columns_enr_insuranceagreementstatus_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_insuranceagreement")
        .join(
            "enr_insuranceagreementstatus",
            on="enr_insuranceagreement.insuranceagreement_id = enr_insuranceagreementstatus.insuranceagreementstatus_insuranceagreement_owningagreementbaseid",
            join_type="LEFT",
        )
        .where(
            "enr_insuranceagreement.insuranceagreement_txmetasource = 'SOL' AND enr_insuranceagreement.insuranceagreement_txmetachange = 'UpsertReplace' AND enr_insuranceagreementstatus.insuranceagreementstatus_txmetachange = 'UpsertReplace' AND enr_insuranceagreementstatus.insuranceagreementstatus_txmetasource = 'SOL'"
        )
    )
