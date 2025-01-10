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


@model(name="sales_affinity.int_pre_seller", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_partyroleinagreement = get_select_columns(
        "enr_partyroleinagreement", "sales_affinity"
    )
    select_columns_enr_partyroleinagreement_no_dts = get_select_column_no_dts(
        "enr_partyroleinagreement", "sales_affinity"
    )
    select_columns_enr_party = get_select_columns("enr_party", "sales_affinity")
    select_columns_enr_party_no_dts = get_select_column_no_dts(
        "enr_party", "sales_affinity"
    )
    select_columns_enr_partyname = get_select_columns("enr_partyname", "sales_affinity")
    select_columns_enr_partyname_no_dts = get_select_column_no_dts(
        "enr_partyname", "sales_affinity"
    )
    select_columns_enr_contactmethod = get_select_columns(
        "enr_contactmethod", "sales_affinity"
    )
    select_columns_enr_contactmethod_no_dts = get_select_column_no_dts(
        "enr_contactmethod", "sales_affinity"
    )
    select_columns_enr_postaladdress = get_select_columns(
        "enr_postaladdress", "sales_affinity"
    )
    select_columns_enr_postaladdress_no_dts = get_select_column_no_dts(
        "enr_postaladdress", "sales_affinity"
    )
    select_columns_enr_country = get_select_columns("enr_country", "sales_affinity")
    select_columns_enr_country_no_dts = get_select_column_no_dts(
        "enr_country", "sales_affinity"
    )
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        [
            "enr_partyroleinagreement",
            "enr_party",
            "enr_partyname",
            "enr_contactmethod",
            "enr_postaladdress",
            "enr_country",
        ],
        "sales_affinity",
    )
    cte_enr_partyroleinagreement_query = get_cte_query(
        "enr_partyroleinagreement", select_columns_enr_partyroleinagreement
    )
    cte_enr_party_query = get_cte_query("enr_party", select_columns_enr_party, "1=1")
    cte_enr_partyname_query = get_cte_query(
        "enr_partyname", select_columns_enr_partyname, "1=1"
    )
    cte_enr_contactmethod_query = get_cte_query(
        "enr_contactmethod", select_columns_enr_contactmethod, "1=1"
    )
    cte_enr_postaladdress_query = get_cte_query(
        "enr_postaladdress", select_columns_enr_postaladdress, "1=1"
    )
    cte_enr_country_query = get_cte_query(
        "enr_country", select_columns_enr_country, "1=1"
    )
    return (
        exp.select()
        .with_("enr_partyroleinagreement", cte_enr_partyroleinagreement_query)
        .with_("enr_party", cte_enr_party_query)
        .with_("enr_partyname", cte_enr_partyname_query)
        .with_("enr_contactmethod", cte_enr_contactmethod_query)
        .with_("enr_postaladdress", cte_enr_postaladdress_query)
        .with_("enr_country", cte_enr_country_query)
        .select(*select_columns_enr_partyroleinagreement_no_dts)
        .select(*select_columns_enr_party_no_dts)
        .select(*select_columns_enr_partyname_no_dts)
        .select(*select_columns_enr_contactmethod_no_dts)
        .select(*select_columns_enr_postaladdress_no_dts)
        .select(*select_columns_enr_country_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_partyroleinagreement")
        .join(
            "enr_party",
            on="enr_partyroleinagreement.partyroleinagreement_party_playingpartyid = enr_party.party_id",
            join_type="INNER",
        )
        .join(
            "enr_partyname",
            on="enr_party.party_id = enr_partyname.partyname_id",
            join_type="INNER",
        )
        .join(
            "enr_contactmethod",
            on="enr_party.party_id = enr_contactmethod.contactmethod_party_preferringpartyid",
            join_type="LEFT",
        )
        .join(
            "enr_postaladdress",
            on="enr_contactmethod.contactmethod_postaladdress_deliveryaddressid = enr_postaladdress.postaladdress_id",
            join_type="LEFT",
        )
        .join(
            "enr_country",
            on="enr_postaladdress.postaladdress_country_postalcountryid = enr_country.country_id",
            join_type="LEFT",
        )
        .where(
            "enr_partyroleinagreement.partyroleinagreement_txmetasource = 'GWAFF' AND enr_partyroleinagreement.partyroleinagreement_partyRoleInAgreementKind = 'Seller' AND enr_partyroleinagreement.partyroleinagreement_txmetachange = 'UpsertReplace' AND enr_party.party_txmetachange = 'UpsertReplace' AND enr_partyname.partyname_txmetachange = 'UpsertReplace' AND enr_contactmethod.contactmethod_txmetachange = 'UpsertReplace' AND enr_postaladdress.postaladdress_txmetachange = 'UpsertReplace' AND enr_country.country_txmetachange = 'UpsertReplace'"
        )
    )
