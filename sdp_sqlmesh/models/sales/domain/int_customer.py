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

# it renders Error: malformed node or string on line 1 if defined in the scope of entrypoint function
# global sales_mvp_columns
# sales_mvp_columns = load_select_columns_from_yaml("sales")

global select_columns_enr_partyroleinagreement
select_columns_enr_partyroleinagreement = get_select_columns(
    "enr_partyroleinagreement", "sales", reduced=True
)
global select_columns_enr_partyroleinagreement_no_dts
select_columns_enr_partyroleinagreement_no_dts = get_select_column_no_dts(
    "enr_partyroleinagreement", "sales", reduced=True
)
global select_columns_enr_party
select_columns_enr_party = get_select_columns("enr_party", "sales", reduced=True)

global select_columns_enr_party_no_dts
select_columns_enr_party_no_dts = get_select_column_no_dts(
    "enr_party", "sales", reduced=True
)

global select_columns_enr_partyname
select_columns_enr_partyname = get_select_columns(
    "enr_partyname", "sales", reduced=True
)

global select_columns_enr_partyname_no_dts
select_columns_enr_partyname_no_dts = get_select_column_no_dts(
    "enr_partyname", "sales", reduced=True
)


@model(name="sales.int_customer", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    # select mimimal set of columns
    # select_columns_enr_partyroleinagreement = [item for item in select_columns_enr_partyroleinagreement if item in sales_mvp_columns]

    # select minimal set of columns, except for dts
    # select_columns_enr_partyroleinagreement_no_dts = [item for item in select_columns_enr_partyroleinagreement_no_dts if item in sales_mvp_columns and not fnmatch.fnmatch(item.lower(), "*meta_load_dts*") ]

    # workoraround for missing lbnr. we define randomly policyholder having lbnr = 1
    transformation = "row_number() over (partition by partyroleinagreement_insuranceagreement_includingagreementbaseid)::DOUBLE as lbnr"
    select_columns_enr_partyroleinagreement_no_dts.append(transformation)

    # select_columns_enr_party = get_select_columns("enr_party", "sales")
    # select mimimal set of columns
    # select_columns_enr_party = [item for item in select_columns_enr_party if item in sales_mvp_columns]

    # select_columns_enr_party_no_dts = get_select_column_no_dts("enr_party", "sales")
    # select minimal set of columns, except for dts
    # select_columns_enr_party_no_dts = [item for item in select_columns_enr_party_no_dts if item in sales_mvp_columns and not fnmatch.fnmatch(item.lower(), "*meta_load_dts*") ]

    # select_columns_enr_partyname = get_select_columns("enr_partyname", "sales")
    # select mimimal set of columns
    # select_columns_enr_partyname = [item for item in select_columns_enr_partyname if item in sales_mvp_columns]

    # select_columns_enr_partyname_no_dts = get_select_column_no_dts(
    #    "enr_partyname", "sales"
    # )
    # select minimal set of columns, except for dts
    # select_columns_enr_partyname_no_dts = [item for item in select_columns_enr_partyname_no_dts if item in sales_mvp_columns and not fnmatch.fnmatch(item.lower(), "*meta_load_dts*") ]

    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_partyroleinagreement", "enr_party", "enr_partyname"], "sales"
    )
    cte_enr_partyroleinagreement_query = get_cte_query(
        "enr_partyroleinagreement", select_columns_enr_partyroleinagreement
    )
    cte_enr_party_query = get_cte_query("enr_party", select_columns_enr_party, "1=1")
    cte_enr_partyname_query = get_cte_query(
        "enr_partyname", select_columns_enr_partyname, "1=1"
    )
    return (
        exp.select()
        .with_("enr_partyroleinagreement", cte_enr_partyroleinagreement_query)
        .with_("enr_party", cte_enr_party_query)
        .with_("enr_partyname", cte_enr_partyname_query)
        .with_(
            "final",
            exp.select(*select_columns_enr_partyroleinagreement_no_dts)
            .select(*select_columns_enr_party_no_dts)
            .select(*select_columns_enr_partyname_no_dts)
            .select(*select_columns_meta_load_dts)
            .from_("enr_partyroleinagreement")
            .join(
                "enr_party",
                on="enr_partyroleinagreement.partyroleinagreement_party_playingpartyid = enr_party.party_id",
                join_type="LEFT",
            )
            .join(
                "enr_partyname",
                on="enr_party.party_id = enr_partyname.partyname_party_ownerid",
                join_type="LEFT",
            )
            .where("1 = 1"),
        )
        .select("*")
        .from_("final")
        .where("lbnr=1")
    )
