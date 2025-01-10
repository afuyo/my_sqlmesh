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


@model(name="sales_affinity.int_productagreement2", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_structuralcomponent = get_select_columns(
        "enr_structuralcomponent", "sales_affinity"
    )
    select_columns_enr_structuralcomponent_no_dts = get_select_column_no_dts(
        "enr_structuralcomponent", "sales_affinity"
    )
    select_columns_enr_coverage = get_select_columns("enr_coverage", "sales_affinity")
    select_columns_enr_coverage_no_dts = get_select_column_no_dts(
        "enr_coverage", "sales_affinity"
    )
    select_columns_int_premium_provspec_coverage = get_select_columns(
        "int_premium_provspec_coverage", "sales_affinity"
    )
    select_columns_int_premium_provspec_coverage_no_dts = get_select_column_no_dts(
        "int_premium_provspec_coverage", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_structuralcomponent", "enr_coverage", "int_premium_provspec_coverage"],
        "sales_affinity",
    )
    cte_enr_structuralcomponent_query = get_cte_query(
        "enr_structuralcomponent", select_columns_enr_structuralcomponent
    )
    cte_enr_coverage_query = get_cte_query(
        "enr_coverage", select_columns_enr_coverage, "1=1"
    )
    cte_int_premium_provspec_coverage_query = get_cte_query(
        "int_premium_provspec_coverage",
        select_columns_int_premium_provspec_coverage,
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_structuralcomponent", cte_enr_structuralcomponent_query)
        .with_("enr_coverage", cte_enr_coverage_query)
        .with_("int_premium_provspec_coverage", cte_int_premium_provspec_coverage_query)
        .select(*select_columns_enr_structuralcomponent_no_dts)
        .select(*select_columns_enr_coverage_no_dts)
        .select(*select_columns_int_premium_provspec_coverage_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_structuralcomponent")
        .join(
            "enr_coverage",
            on="enr_structuralcomponent.structuralcomponent_id = enr_coverage.coverage_structuralcomponent_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_premium_provspec_coverage",
            on="enr_coverage.coverage_id = int_premium_provspec_coverage.covprem_premium_coverage_providingagreementbaseid",
            join_type="INNER",
        )
        .where(
            "enr_structuralcomponent.structuralcomponent_txmetasource = 'GWAFF' AND enr_coverage.coverage_txmetasource = 'GWAFF' AND enr_structuralcomponent.structuralcomponent_txmetachange = 'UpsertReplace' AND enr_coverage.coverage_txmetachange = 'UpsertReplace'"
        )
    )
