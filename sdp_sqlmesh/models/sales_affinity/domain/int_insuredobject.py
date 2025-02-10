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


@model(name="sales_affinity.int_insuredobject", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_insuredobject = get_select_columns(
        "enr_insuredobject", "sales_affinity"
    )
    select_columns_enr_insuredobject_no_dts = get_select_column_no_dts(
        "enr_insuredobject", "sales_affinity"
    )
    select_columns_enr_manufactureditem = get_select_columns(
        "enr_manufactureditem", "sales_affinity"
    )
    select_columns_enr_manufactureditem_no_dts = get_select_column_no_dts(
        "enr_manufactureditem", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_insuredobject", "enr_manufactureditem"], "sales_affinity"
    )
    cte_enr_insuredobject_query = get_cte_query(
        "enr_insuredobject", select_columns_enr_insuredobject
    )
    cte_enr_manufactureditem_query = get_cte_query(
        "enr_manufactureditem", select_columns_enr_manufactureditem, "1=1"
    )
    return (
        exp.select()
        .with_("enr_insuredobject", cte_enr_insuredobject_query)
        .with_("enr_manufactureditem", cte_enr_manufactureditem_query)
        .select(*select_columns_enr_insuredobject_no_dts)
        .select(*select_columns_enr_manufactureditem_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_insuredobject")
        .join(
            "enr_manufactureditem",
            on="enr_insuredobject.insuredobject_manufactureditem_playingphysicalobjectid = enr_manufactureditem.manufactureditem_id",
            join_type="LEFT",
        )
        .where(
            "enr_insuredobject.insuredobject_txmetasource = 'GWAFF' AND enr_insuredobject.insuredobject_txmetachange = 'UpsertReplace' AND enr_manufactureditem.manufactureditem_txmetasource = 'GWAFF' AND enr_manufactureditem.manufactureditem_txmetachange = 'UpsertReplace'"
        )
    )
