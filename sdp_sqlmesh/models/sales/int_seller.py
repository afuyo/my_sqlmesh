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
    name="sales.int_seller",
    is_sql=True,
    depends_on=["sales.int_seller"],
    kind=dict(
        name=ModelKindName.INCREMENTAL_BY_TIME_RANGE,
        time_column="meta_load_dts",
        batch_size=30,
    ),
    partitioned_by=["month(meta_load_dts)"],
    cron="@daily",
    start="2024-10-01",
)

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_enr_partyroleinagreement = get_select_columns(
        "enr_partyroleinagreement"
    )
    select_columns_enr_partyroleinagreement_no_dts = get_select_column_no_dts(
        "enr_partyroleinagreement"
    )
    select_columns_enr_group = get_select_columns("enr_group")
    select_columns_enr_group_no_dts = get_select_column_no_dts("enr_group")
    select_columns_enr_groupmember = get_select_columns("enr_groupmember")
    select_columns_enr_groupmember_no_dts = get_select_column_no_dts("enr_groupmember")
    select_columns_enr_partyname = get_select_columns("enr_partyname")
    select_columns_enr_partyname_no_dts = get_select_column_no_dts("enr_partyname")
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        ["enr_partyroleinagreement", "enr_group", "enr_groupmember", "enr_partyname"]
    )
    cte_enr_partyroleinagreement_query = get_cte_query(
        "enr_partyroleinagreement", select_columns_enr_partyroleinagreement
    )
    cte_enr_group_query = get_cte_query("enr_group", select_columns_enr_group, "1=1")
    cte_enr_groupmember_query = get_cte_query(
        "enr_groupmember", select_columns_enr_groupmember, "1=1"
    )
    cte_enr_partyname_query = get_cte_query(
        "enr_partyname", select_columns_enr_partyname, "1=1"
    )
    return (
        exp.select()
        .with_("enr_partyroleinagreement", cte_enr_partyroleinagreement_query)
        .with_("enr_group", cte_enr_group_query)
        .with_("enr_groupmember", cte_enr_groupmember_query)
        .with_("enr_partyname", cte_enr_partyname_query)
        .select(*select_columns_enr_partyroleinagreement_no_dts)
        .select(*select_columns_enr_group_no_dts)
        .select(*select_columns_enr_groupmember_no_dts)
        .select(*select_columns_enr_partyname_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_partyroleinagreement")
        .join(
            "enr_group",
            on="enr_partyroleinagreement.partyroleinagreement_party_playingpartyid = enr_group.group_party_isid",
            join_type="LEFT",
        )
        .join(
            "enr_groupmember",
            on="enr_group.group_id = enr_groupmember.groupmember_groupmembership_groupid",
            join_type="LEFT",
        )
        .join(
            "enr_partyname",
            on="enr_groupmember.groupmember_party_playingpartyid = enr_partyname.partyname_id",
            join_type="LEFT",
        )
        .where(
            "enr_partyroleinagreement.partyroleinagreement_partyroleinagreementkind = 'Seller' AND enr_partyroleinagreement.partyroleinagreement_rolekind = 'Party Role'"
        )
    )
