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
    name="sales_affinity.int_int_configuredproduct",
    is_sql=True,
    depends_on=["sales_affinity.int_int_configuredproduct"],
    kind=dict(
        name=ModelKindName.INCREMENTAL_BY_TIME_RANGE,
        time_column="meta_load_dts",
        batch_size=30,
    ),
    partitioned_by=["month(meta_load_dts)"],
    cron="@daily",
    start="2024-01-01 ",
)

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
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
        ["enr_productassociation", "enr_productspecification"]
    )
    cte_enr_productassociation_query = get_cte_query(
        "enr_productassociation", select_columns_enr_productassociation
    )
    cte_enr_productspecification_query = get_cte_query(
        "enr_productspecification", select_columns_enr_productspecification, "1=1"
    )
    return (
        exp.select()
        .with_("enr_productassociation", cte_enr_productassociation_query)
        .with_("enr_productspecification", cte_enr_productspecification_query)
        .select(*select_columns_enr_productassociation_no_dts)
        .select(*select_columns_enr_productspecification_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_productassociation")
        .join(
            "enr_productspecification",
            on="enr_productassociation.productassociation_coveragespecification_associatedproductspecificationbaseid = enr_productspecification.productspecification_id",
            join_type="LEFT",
        )
        .where("enr_productassociation.productassociation_txmetasource = 'GWAFF'")
    )
