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


@model(name="sales_affinity.int_pre_premium_provspec", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_premium = get_select_columns("enr_premium", "sales_affinity")
    select_columns_enr_premium_no_dts = get_select_column_no_dts(
        "enr_premium", "sales_affinity"
    )
    select_columns_enr_premiumprovisionspecification = get_select_columns(
        "enr_premiumprovisionspecification", "sales_affinity"
    )
    select_columns_enr_premiumprovisionspecification_no_dts = get_select_column_no_dts(
        "enr_premiumprovisionspecification", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_premium", "enr_premiumprovisionspecification"], "sales_affinity"
    )
    cte_enr_premium_query = get_cte_query("enr_premium", select_columns_enr_premium)
    cte_enr_premiumprovisionspecification_query = get_cte_query(
        "enr_premiumprovisionspecification",
        select_columns_enr_premiumprovisionspecification,
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_premium", cte_enr_premium_query)
        .with_(
            "enr_premiumprovisionspecification",
            cte_enr_premiumprovisionspecification_query,
        )
        .select(*select_columns_enr_premium_no_dts)
        .select(*select_columns_enr_premiumprovisionspecification_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_premium")
        .join(
            "enr_premiumprovisionspecification",
            on="enr_premium.premium_premiumprovisionspecification_isbasedonspecificationid = enr_premiumprovisionspecification.premiumprovisionspecification_id",
            join_type="INNER",
        )
        .where(
            "enr_premium.premium_txmetasource = 'GWAFF' AND enr_premium.premium_txmetachange = 'UpsertReplace' AND enr_premiumprovisionspecification.premiumprovisionspecification_txmetachange = 'UpsertReplace'"
        )
    )
