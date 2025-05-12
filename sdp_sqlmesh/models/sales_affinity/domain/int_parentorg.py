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


select_columns_enr_childorganization = get_select_columns(
    "enr_childorganization", "sales_affinity", reduced=True
)
select_columns_enr_childorganization_no_dts = get_select_column_no_dts(
    "enr_childorganization", "sales_affinity", reduced=True
)
select_columns_enr_organizationrelationship = get_select_columns(
    "enr_organizationrelationship", "sales_affinity", reduced=True
)
select_columns_enr_organizationrelationship_no_dts = get_select_column_no_dts(
    "enr_organizationrelationship", "sales_affinity", reduced=True
)
select_columns_enr_parentorganization = get_select_columns(
    "enr_parentorganization", "sales_affinity", reduced=True
)
select_columns_enr_parentorganization_no_dts = get_select_column_no_dts(
    "enr_parentorganization", "sales_affinity", reduced=True
)
select_columns_int_party_parentorg = get_select_columns(
    "int_party_parentorg", "sales_affinity", reduced=True
)
select_columns_int_party_parentorg_no_dts = get_select_column_no_dts(
    "int_party_parentorg", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "enr_childorganization",
        "enr_organizationrelationship",
        "enr_parentorganization",
        "int_party_parentorg",
    ],
    "sales_affinity",
)


@model(name="sales_affinity.int_parentorg", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_enr_childorganization_query = get_cte_query(
        "enr_childorganization", select_columns_enr_childorganization, "1=1"
    )
    cte_enr_organizationrelationship_query = get_cte_query(
        "enr_organizationrelationship",
        select_columns_enr_organizationrelationship,
        "1=1",
    )
    cte_enr_parentorganization_query = get_cte_query(
        "enr_parentorganization", select_columns_enr_parentorganization, "1=1"
    )
    cte_int_party_parentorg_query = get_cte_int_query(
        "int_party_parentorg",
        select_columns_int_party_parentorg,
        "sales_affinity",
        "1=1",
    )
    return (
        exp.select()
        .with_("enr_childorganization", cte_enr_childorganization_query)
        .with_("enr_organizationrelationship", cte_enr_organizationrelationship_query)
        .with_("enr_parentorganization", cte_enr_parentorganization_query)
        .with_("int_party_parentorg", cte_int_party_parentorg_query)
        .select(*select_columns_enr_childorganization_no_dts)
        .select(*select_columns_enr_organizationrelationship_no_dts)
        .select(*select_columns_enr_parentorganization_no_dts)
        .select(*select_columns_int_party_parentorg_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("enr_childorganization")
        .join(
            "enr_organizationrelationship",
            on="enr_childorganization.childorganization_id = enr_organizationrelationship.organizationrelationship_ChildOrganization_ChildId",
            join_type="LEFT",
        )
        .join(
            "enr_parentorganization",
            on="enr_organizationrelationship.organizationrelationship_parentorganization_parentid = enr_parentorganization.parentorganization_id",
            join_type="LEFT",
        )
        .join(
            "int_party_parentorg",
            on="enr_parentorganization.parentorganization_party_playingpartyid = int_party_parentorg.parentorg_party_id",
            join_type="LEFT",
        )
        .where(
            "enr_childorganization.childorganization_txmetasource = 'GWAFF' AND enr_childorganization.childorganization_txmetachange = 'UpsertReplace' AND enr_organizationrelationship.organizationrelationship_txmetasource = 'GWAFF' AND enr_organizationrelationship.organizationrelationship_txmetachange = 'UpsertReplace' AND enr_parentorganization.parentorganization_txmetasource = 'GWAFF' AND enr_parentorganization.parentorganization_txmetachange = 'UpsertReplace'"
        )
    )
