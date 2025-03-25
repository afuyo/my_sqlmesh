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


select_columns_enr_partyroleinagreement = get_select_columns(
    "enr_partyroleinagreement", "sales_affinity", reduced=True
)
select_columns_enr_partyroleinagreement_no_dts = get_select_column_no_dts(
    "enr_partyroleinagreement", "sales_affinity", reduced=True
)
select_columns_int_pre_party = get_select_columns(
    "int_pre_party", "sales_affinity", reduced=True
)
select_columns_int_pre_party_no_dts = get_select_column_no_dts(
    "int_pre_party", "sales_affinity", reduced=True
)
select_columns_int_parentorg = get_select_columns(
    "int_parentorg", "sales_affinity", reduced=True
)
select_columns_int_parentorg_no_dts = get_select_column_no_dts(
    "int_parentorg", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    ["enr_partyroleinagreement", "int_pre_party", "int_parentorg"], "sales_affinity"
)


@model(name="sales_affinity.int_pre_agreement_producer", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_partyroleinagreement_query = get_cte_query(
        "enr_partyroleinagreement", select_columns_enr_partyroleinagreement
    )
    cte_int_pre_party_query = get_cte_int_query(
        "int_pre_party", select_columns_int_pre_party, "sales_affinity", "1=1"
    )
    cte_int_parentorg_query = get_cte_int_query(
        "int_parentorg", select_columns_int_parentorg, "sales_affinity", "1=1"
    )
    return (
        exp.select()
        .with_("enr_partyroleinagreement", cte_enr_partyroleinagreement_query)
        .with_("int_pre_party", cte_int_pre_party_query)
        .with_("int_parentorg", cte_int_parentorg_query)
        .select(*select_columns_enr_partyroleinagreement_no_dts)
        .select(*select_columns_int_pre_party_no_dts)
        .select(*select_columns_int_parentorg_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_partyroleinagreement")
        .join(
            "int_pre_party",
            on="enr_partyroleinagreement.partyroleinagreement_party_playingpartyid = int_pre_party.party_id",
            join_type="INNER",
        )
        .join(
            "int_parentorg",
            on="int_pre_party.party_id = int_parentorg.childorganization_party_playingpartyid",
            join_type="LEFT",
        )
        .where(
            "enr_partyroleinagreement.partyroleinagreement_txmetasource = 'GWAFF' AND enr_partyroleinagreement.partyroleinagreement_partyRoleInAgreementKind = 'Agreement Producer' AND enr_partyroleinagreement.partyroleinagreement_txmetachange = 'UpsertReplace'"
        )
    )
