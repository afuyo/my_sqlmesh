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

select_columns_enr_insuranceagreement = get_select_columns(
    "enr_insuranceagreement", "sales_se", reduced=True
)
select_columns_enr_insuranceagreement_no_dts = get_select_column_no_dts(
    "enr_insuranceagreement", "sales_se", reduced=True
)
select_columns_enr_insuranceagreementstatus = get_select_columns(
    "enr_insuranceagreementstatus", "sales_se", reduced=True
)

select_columns_enr_insuranceagreementstatus_no_dts = get_select_column_no_dts(
    "enr_insuranceagreementstatus", "sales_se", reduced=True
)

select_columns_enr_structuralcomponent = get_select_columns(
    "enr_structuralcomponent", "sales_se", reduced=True
)

select_columns_enr_structuralcomponent_no_dts = get_select_column_no_dts(
    "enr_structuralcomponent", "sales_se", reduced=True
)

select_columns_enr_coverage = get_select_columns(
    "enr_coverage", "sales_se", reduced=True
)

select_columns_enr_coverage_no_dts = get_select_column_no_dts(
    "enr_coverage", "sales_se", reduced=True
)
select_columns_enr_premium = get_select_columns("enr_premium", "sales_se", reduced=True)
select_columns_enr_premium_no_dts = get_select_column_no_dts(
    "enr_premium", "sales_se", reduced=True
)
select_columns_enr_premiumprovisionspecification = get_select_columns(
    "enr_premiumprovisionspecification", "sales_se", reduced=True
)
select_columns_enr_premiumprovisionspecification_no_dts = get_select_column_no_dts(
    "enr_premiumprovisionspecification", "sales_se", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "enr_insuranceagreement",
        "enr_insuranceagreementstatus",
        "enr_structuralcomponent",
        "enr_coverage",
        "enr_premium",
        "enr_premiumprovisionspecification",
    ],
    "sales_se",
)


@model(name="sales_se.int_productagreement", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_insuranceagreement_query = get_cte_query(
        "enr_insuranceagreement", select_columns_enr_insuranceagreement
    )
    cte_enr_insuranceagreementstatus_query = get_cte_query(
        "enr_insuranceagreementstatus",
        select_columns_enr_insuranceagreementstatus,
        "1=1",
    )
    cte_enr_structuralcomponent_query = get_cte_query(
        "enr_structuralcomponent", select_columns_enr_structuralcomponent, "1=1"
    )
    cte_enr_coverage_query = get_cte_query(
        "enr_coverage", select_columns_enr_coverage, "1=1"
    )
    cte_enr_premium_query = get_cte_query(
        "enr_premium", select_columns_enr_premium, "1=1"
    )
    cte_enr_premiumprovisionspecification_query = get_cte_query(
        "enr_premiumprovisionspecification",
        select_columns_enr_premiumprovisionspecification,
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_insuranceagreement", cte_enr_insuranceagreement_query)
        .with_("enr_insuranceagreementstatus", cte_enr_insuranceagreementstatus_query)
        .with_("enr_structuralcomponent", cte_enr_structuralcomponent_query)
        .with_("enr_coverage", cte_enr_coverage_query)
        .with_("enr_premium", cte_enr_premium_query)
        .with_(
            "enr_premiumprovisionspecification",
            cte_enr_premiumprovisionspecification_query,
        )
        .select(*select_columns_enr_insuranceagreement_no_dts)
        .select(*select_columns_enr_insuranceagreementstatus_no_dts)
        .select(*select_columns_enr_structuralcomponent_no_dts)
        .select(*select_columns_enr_coverage_no_dts)
        .select(*select_columns_enr_premium_no_dts)
        .select(*select_columns_enr_premiumprovisionspecification_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_insuranceagreement")
        .join(
            "enr_insuranceagreementstatus",
            on="enr_insuranceagreement.insuranceagreement_id = enr_insuranceagreementstatus.insuranceagreementstatus_insuranceagreement_owningagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_structuralcomponent",
            on="enr_insuranceagreement.insuranceagreement_id = enr_structuralcomponent.structuralcomponent_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_coverage",
            on="enr_coverage.coverage_structuralcomponent_includingagreementbaseid = enr_structuralcomponent.structuralcomponent_id",
            join_type="LEFT",
        )
        .join(
            "enr_premium",
            on="enr_coverage.coverage_id = enr_premium.premium_coverage_providingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_premiumprovisionspecification",
            on="enr_premium.premium_premiumprovisionspecification_isbasedonspecificationid = enr_premiumprovisionspecification.premiumprovisionspecification_id",
            join_type="LEFT",
        )
        .where(
            "enr_insuranceagreement.insuranceagreement_txmetasource = 'HAC' AND enr_premium.premium_txmetasource = 'HAC' AND enr_insuranceagreementstatus.insuranceagreementstatus_txmetasource = 'HAC' AND enr_structuralcomponent.structuralcomponent_txmetasource = 'HAC' AND enr_coverage.coverage_txmetasource = 'HAC' AND enr_structuralcomponent.structuralcomponent_txmetachange = 'UpsertReplace' AND enr_insuranceagreement.insuranceagreement_txmetachange = 'UpsertReplace' AND enr_insuranceagreementstatus.insuranceagreementstatus_txmetachange = 'UpsertReplace' AND enr_coverage.coverage_txmetachange = 'UpsertReplace'"
        )
    )
