from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
    get_cte_int_query,
)


select_columns_int_insuranceagreement_full = get_select_columns(
    "int_insuranceagreement_full", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_full_no_dts = get_select_column_no_dts(
    "int_insuranceagreement_full", "sales_affinity", reduced=True
)
select_columns_enr_structuralcomponent = get_select_columns(
    "enr_structuralcomponent", "sales_affinity", reduced=True
)
select_columns_enr_structuralcomponent_no_dts = get_select_column_no_dts(
    "enr_structuralcomponent", "sales_affinity", reduced=True
)
select_columns_enr_coverage = get_select_columns(
    "enr_coverage", "sales_affinity", reduced=True
)
select_columns_enr_coverage_no_dts = get_select_column_no_dts(
    "enr_coverage", "sales_affinity", reduced=True
)
select_columns_int_premium_provspec_coverage = get_select_columns(
    "int_premium_provspec_coverage", "sales_affinity", reduced=True
)
select_columns_int_premium_provspec_coverage_no_dts = get_select_column_no_dts(
    "int_premium_provspec_coverage", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_insuranceagreement_full",
        "enr_structuralcomponent",
        "enr_coverage",
        "int_premium_provspec_coverage",
    ],
    "sales_affinity",
)


@model(name="sales_affinity.int_productagreement3", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_insuranceagreement_full_query = get_cte_int_query(
        "int_insuranceagreement_full",
        select_columns_int_insuranceagreement_full,
        "sales_affinity",
    )
    cte_enr_structuralcomponent_query = get_cte_query(
        "enr_structuralcomponent", select_columns_enr_structuralcomponent, "1=1"
    )
    cte_enr_coverage_query = get_cte_query(
        "enr_coverage", select_columns_enr_coverage, "1=1"
    )
    cte_int_premium_provspec_coverage_query = get_cte_int_query(
        "int_premium_provspec_coverage",
        select_columns_int_premium_provspec_coverage,
        "sales_affinity",
        "1=1",
    )
    return (
        exp.select()
        .with_("int_insuranceagreement_full", cte_int_insuranceagreement_full_query)
        .with_("enr_structuralcomponent", cte_enr_structuralcomponent_query)
        .with_("enr_coverage", cte_enr_coverage_query)
        .with_("int_premium_provspec_coverage", cte_int_premium_provspec_coverage_query)
        .select(*select_columns_int_insuranceagreement_full_no_dts)
        .select(*select_columns_enr_structuralcomponent_no_dts)
        .select(*select_columns_enr_coverage_no_dts)
        .select(*select_columns_int_premium_provspec_coverage_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_insuranceagreement_full")
        .join(
            "enr_structuralcomponent",
            on="int_insuranceagreement_full.policyperiod_insuranceagreement_id = enr_structuralcomponent.structuralcomponent_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "enr_coverage",
            on="enr_structuralcomponent.structuralcomponent_id = enr_coverage.coverage_structuralcomponent_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_premium_provspec_coverage",
            on="enr_coverage.coverage_id = int_premium_provspec_coverage.covprem_premium_coverage_providingagreementbaseid",
            join_type="LEFT",
        )
        .where(
            "enr_structuralcomponent.structuralcomponent_txmetasource = 'GWAFF' AND enr_coverage.coverage_txmetasource = 'GWAFF' AND enr_structuralcomponent.structuralcomponent_txmetachange = 'UpsertReplace' AND enr_coverage.coverage_txmetachange = 'UpsertReplace'"
        )
    )
