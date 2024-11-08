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
    name="sales_affinity.int_int_insuranceagreement",
    is_sql=True,
    depends_on=["sales_affinity.int_int_insuranceagreement"],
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
    select_columns_enr_insuranceagreement = get_select_columns("enr_insuranceagreement")
    select_columns_enr_insuranceagreement_no_dts = get_select_column_no_dts(
        "enr_insuranceagreement"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_insuranceagreement"]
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
        .where("enr_insuranceagreement.insuranceagreement_txmetasource = 'GWAFF'")
    )
