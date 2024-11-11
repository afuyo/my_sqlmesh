from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from sqlmesh.core.model.kind import ModelKindName
from metadatautils.modelmetadata import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
)


@model(
    name="sales_se.int_object",
    is_sql=True,
    depends_on=["sales_se.int_object"],
    kind=dict(
        name=ModelKindName.INCREMENTAL_BY_TIME_RANGE,
        time_column="meta_load_dts",
        batch_size=30,
    ),
    partitioned_by=["month(meta_load_dts)"],
    cron="@daily",
    start="2024-04-01",
)

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_coveragespecification = get_select_columns(
        "enr_coveragespecification"
    )
    select_columns_enr_coveragespecification_no_dts = get_select_column_no_dts(
        "enr_coveragespecification"
    )
    select_columns_enr_productassociation = get_select_columns("enr_productassociation")
    select_columns_enr_productassociation_no_dts = get_select_column_no_dts(
        "enr_productassociation"
    )
    select_columns_enr_productspecification = get_select_columns(
        "enr_productspecification"
    )
    select_columns_enr_productspecification_no_dts = get_select_column_no_dts(
        "enr_productspecification"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        [
            "enr_coveragespecification",
            "enr_productassociation",
            "enr_productspecification",
        ]
    )
    cte_enr_coveragespecification_query = get_cte_query(
        "enr_coveragespecification", select_columns_enr_coveragespecification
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
        .where("enr_coveragespecification.coveragespecification_txmetasource = 'HAC'")
    )
