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


select_columns_enr_party = get_select_columns(
    "enr_party", "sales_affinity", reduced=True
)
select_columns_enr_party_no_dts = get_select_column_no_dts(
    "enr_party", "sales_affinity", reduced=True
)
select_columns_enr_partyname = get_select_columns(
    "enr_partyname", "sales_affinity", reduced=True
)
select_columns_enr_partyname_no_dts = get_select_column_no_dts(
    "enr_partyname", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    ["enr_party", "enr_partyname"], "sales_affinity"
)


@model(name="sales_affinity.int_pre_party", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_party_query = get_cte_query("enr_party", select_columns_enr_party, "1=1")
    cte_enr_partyname_query = get_cte_query(
        "enr_partyname",
        select_columns_enr_partyname,
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_party", cte_enr_party_query)
        .with_("enr_partyname", cte_enr_partyname_query)
        .select(*select_columns_enr_party_no_dts)
        .select(*select_columns_enr_partyname_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_party")
        .join(
            "enr_partyname",
            on="enr_party.party_id = enr_partyname.partyname_party_ownerid",
            join_type="LEFT",
        )
        .where(
            "enr_party.party_txmetasource = 'GWAFF' AND enr_partyname.partyname_txmetasource = 'GWAFF' AND enr_party.party_txmetachange = 'UpsertReplace' AND enr_partyname.partyname_txmetachange = 'UpsertReplace'"
        )
    )
