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
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    ["enr_structuralcomponent", "enr_coverage"], "sales_se"
)


@model(name="sales_se.int_coverage", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_structuralcomponent_query = get_cte_query(
        "enr_structuralcomponent", select_columns_enr_structuralcomponent
    )
    cte_enr_coverage_query = get_cte_query(
        "enr_coverage", select_columns_enr_coverage, "1=1"
    )
    return (
        exp.select()
        .with_("enr_structuralcomponent", cte_enr_structuralcomponent_query)
        .with_("enr_coverage", cte_enr_coverage_query)
        .select(*select_columns_enr_structuralcomponent_no_dts)
        .select(*select_columns_enr_coverage_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_structuralcomponent")
        .join(
            "enr_coverage",
            on="enr_coverage.coverage_structuralcomponent_includingagreementbaseid = enr_structuralcomponent.structuralcomponent_id",
            join_type="LEFT",
        )
        .where(
            "enr_structuralcomponent.structuralcomponent_txmetasource = 'SOL' AND enr_coverage.coverage_txmetasource = 'SOL' AND enr_coverage.coverage_txmetachange = 'UpsertReplace' AND enr_structuralcomponent.structuralcomponent_txmetachange = 'UpsertReplace'"
        )
    )
