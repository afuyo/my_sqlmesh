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


@model(name="sales.int_jt_product_premium", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_insuranceagreement = get_select_columns(
        "enr_insuranceagreement", "sales"
    )
    select_columns_enr_insuranceagreement_no_dts = get_select_column_no_dts(
        "enr_insuranceagreement", "sales"
    )
    select_columns_enr_jt_insuranceagreement_premium = get_select_columns(
        "enr_jt_insuranceagreement_premium", "sales"
    )
    select_columns_enr_jt_insuranceagreement_premium_no_dts = get_select_column_no_dts(
        "enr_jt_insuranceagreement_premium", "sales"
    )
    select_columns_enr_premium = get_select_columns("enr_premium", "sales")
    select_columns_enr_premium_no_dts = get_select_column_no_dts("enr_premium", "sales")
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_insuranceagreement", "enr_jt_insuranceagreement_premium", "enr_premium"],
        "sales",
    )
    cte_enr_insuranceagreement_query = get_cte_query(
        "enr_insuranceagreement", select_columns_enr_insuranceagreement
    )
    cte_enr_jt_insuranceagreement_premium_query = get_cte_query(
        "enr_jt_insuranceagreement_premium",
        select_columns_enr_jt_insuranceagreement_premium,
        "1=1",
    )
    cte_enr_premium_query = get_cte_query(
        "enr_premium", select_columns_enr_premium, "1=1"
    )
    return (
        exp.select()
        .with_("enr_insuranceagreement", cte_enr_insuranceagreement_query)
        .with_(
            "enr_jt_insuranceagreement_premium",
            cte_enr_jt_insuranceagreement_premium_query,
        )
        .with_("enr_premium", cte_enr_premium_query)
        .select(*select_columns_enr_insuranceagreement_no_dts)
        .select(*select_columns_enr_jt_insuranceagreement_premium_no_dts)
        .select(*select_columns_enr_premium_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_insuranceagreement")
        .join(
            "enr_jt_insuranceagreement_premium",
            on="enr_insuranceagreement.insuranceagreement_id = enr_jt_insuranceagreement_premium.jt_insuranceagreement_premium_insuranceagreement",
            join_type="LEFT",
        )
        .join(
            "enr_premium",
            on="enr_jt_insuranceagreement_premium.jt_insuranceagreement_premium_premium = enr_premium.premium_id",
            join_type="LEFT",
        )
        .where(
            "enr_premium.premium_typename IN ('Policy_Level_Coverage_Net_Premium', 'HELÅRLIG-IALT-PRM')"
        )
    )
