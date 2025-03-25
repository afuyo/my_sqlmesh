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


select_columns_int_insuranceagreement = get_select_columns(
    "int_insuranceagreement", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_no_dts = get_select_column_no_dts(
    "int_insuranceagreement", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_policyterm = get_select_columns(
    "int_insuranceagreement_policyterm", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_policyterm_no_dts = get_select_column_no_dts(
    "int_insuranceagreement_policyterm", "sales_affinity", reduced=True
)
select_columns_int_premium_provspec_policyterm = get_select_columns(
    "int_premium_provspec_policyterm", "sales_affinity", reduced=True
)
select_columns_int_premium_provspec_policyterm_no_dts = get_select_column_no_dts(
    "int_premium_provspec_policyterm", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_policyperiod = get_select_columns(
    "int_insuranceagreement_policyperiod", "sales_affinity", reduced=True
)
select_columns_int_insuranceagreement_policyperiod_no_dts = get_select_column_no_dts(
    "int_insuranceagreement_policyperiod", "sales_affinity", reduced=True
)
select_columns_enr_insuranceagreementstatus = get_select_columns(
    "enr_insuranceagreementstatus", "sales_affinity", reduced=True
)
select_columns_enr_insuranceagreementstatus_no_dts = get_select_column_no_dts(
    "enr_insuranceagreementstatus", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_insuranceagreement",
        "int_insuranceagreement_policyterm",
        "int_premium_provspec_policyterm",
        "int_insuranceagreement_policyperiod",
        "enr_insuranceagreementstatus",
    ],
    "sales_affinity",
)


@model(name="sales_affinity.int_productagreement1", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_insuranceagreement_query = get_cte_int_query(
        "int_insuranceagreement",
        select_columns_int_insuranceagreement,
        "sales_affinity",
    )
    cte_int_insuranceagreement_policyterm_query = get_cte_int_query(
        "int_insuranceagreement_policyterm",
        select_columns_int_insuranceagreement_policyterm,
        "sales_affinity",
        "1=1",
    )
    cte_int_premium_provspec_policyterm_query = get_cte_int_query(
        "int_premium_provspec_policyterm",
        select_columns_int_premium_provspec_policyterm,
        "sales_affinity",
        "1=1",
    )
    cte_int_insuranceagreement_policyperiod_query = get_cte_int_query(
        "int_insuranceagreement_policyperiod",
        select_columns_int_insuranceagreement_policyperiod,
        "sales_affinity",
        "1=1",
    )
    cte_enr_insuranceagreementstatus_query = get_cte_query(
        "enr_insuranceagreementstatus",
        select_columns_enr_insuranceagreementstatus,
        "1=1",
    )
    return (
        exp.select()
        .with_("int_insuranceagreement", cte_int_insuranceagreement_query)
        .with_(
            "int_insuranceagreement_policyterm",
            cte_int_insuranceagreement_policyterm_query,
        )
        .with_(
            "int_premium_provspec_policyterm", cte_int_premium_provspec_policyterm_query
        )
        .with_(
            "int_insuranceagreement_policyperiod",
            cte_int_insuranceagreement_policyperiod_query,
        )
        .with_("enr_insuranceagreementstatus", cte_enr_insuranceagreementstatus_query)
        .select(*select_columns_int_insuranceagreement_no_dts)
        .select(*select_columns_int_insuranceagreement_policyterm_no_dts)
        .select(*select_columns_int_premium_provspec_policyterm_no_dts)
        .select(*select_columns_int_insuranceagreement_policyperiod_no_dts)
        .select(*select_columns_enr_insuranceagreementstatus_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_insuranceagreement")
        .join(
            "int_insuranceagreement_policyterm",
            on="int_insuranceagreement.insuranceagreement_id = int_insuranceagreement_policyterm.policyterm_insuranceagreement_insuranceagreement_includingagreementid",
            join_type="LEFT",
        )
        .join(
            "int_premium_provspec_policyterm",
            on="int_insuranceagreement_policyterm.policyterm_insuranceagreement_id = int_premium_provspec_policyterm.policyterm_premium_insuranceagreement_providingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_insuranceagreement_policyperiod",
            on="int_insuranceagreement_policyterm.policyterm_insuranceagreement_id = int_insuranceagreement_policyperiod.policyperiod_insuranceagreement_insuranceagreement_includingagreementid",
            join_type="LEFT",
        )
        .join(
            "enr_insuranceagreementstatus",
            on="int_insuranceagreement_policyperiod.policyperiod_insuranceagreement_id = enr_insuranceagreementstatus.insuranceagreementstatus_insuranceagreement_owningagreementbaseid",
            join_type="LEFT",
        )
        .where(
            "enr_insuranceagreementstatus.insuranceagreementstatus_txmetachange = 'UpsertReplace' AND int_insuranceagreement.insuranceagreement_typename = 'Non-versioned Agreement'"
        )
    )
