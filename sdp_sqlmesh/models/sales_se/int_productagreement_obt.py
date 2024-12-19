from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_int_query,
)


# Driving table select columns
select_columns_int_productagreement = get_select_columns(
    "int_productagreement", "sales_se", reduced=True
)
select_columns_int_productagreement_no_dts = get_select_column_no_dts(
    "int_productagreement", "sales_se", reduced=True
)

select_columns_int_object = get_select_columns("int_object", "sales_se", reduced=True)
select_columns_int_object_no_dts = get_select_column_no_dts(
    "int_object", "sales_se", reduced=True
)

select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    ["int_productagreement", "int_object"], "sales_se"
)


@model(name="sales_se.int_productagreement_obt", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_productagreement_query = get_cte_int_query(
        "int_productagreement", select_columns_int_productagreement, "sales_se"
    )
    cte_int_object_query = get_cte_int_query(
        "int_object", select_columns_int_object, "sales_se", "1=1"
    )
    return (
        exp.select()
        .with_("int_productagreement", cte_int_productagreement_query)
        .with_("int_object", cte_int_object_query)
        .select(*select_columns_int_productagreement_no_dts)
        .select(*select_columns_int_object_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_productagreement")
        .join(
            "int_object",
            on="int_productagreement.coverage_coveragespecification_isbasedonspecificationid = int_object.coveragespecification_id",
            join_type="LEFT",
        )
        .where("1 = 1")
    )
