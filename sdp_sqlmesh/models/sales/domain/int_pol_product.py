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

select_columns_int_insuranceagreement_identifier = get_select_columns(
    "int_insuranceagreement_identifier", "sales", reduced=True
)

select_columns_int_insuranceagreement_identifier_no_dts = get_select_column_no_dts(
    "int_insuranceagreement_identifier", "sales", reduced=True
)


select_columns_enr_txagreementadministrativeactivity = get_select_columns(
    "enr_txagreementadministrativeactivity", "sales", reduced=True
)

select_columns_enr_txagreementadministrativeactivity_no_dts = get_select_column_no_dts(
    "enr_txagreementadministrativeactivity", "sales", reduced=True
)


select_columns_enr_insuranceagreementstatus = get_select_columns(
    "enr_insuranceagreementstatus", "sales", reduced=True
)

select_columns_enr_insuranceagreementstatus_no_dts = get_select_column_no_dts(
    "enr_insuranceagreementstatus", "sales", reduced=True
)


select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_insuranceagreement_identifier",
        "enr_txagreementadministrativeactivity",
        "enr_insuranceagreementstatus",
    ],
    "sales",
)


@model(name="sales.int_pol_product", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_insuranceagreement_identifier_query = get_cte_int_query(
        "int_insuranceagreement_identifier",
        select_columns_int_insuranceagreement_identifier,
        "sales",
        "1=1",
    )
    cte_enr_txagreementadministrativeactivity_query = get_cte_query(
        "enr_txagreementadministrativeactivity",
        select_columns_enr_txagreementadministrativeactivity,
        "enr_txagreementadministrativeactivity.txagreementadministrativeactivity_txtypecode <> 'PREP'",
    )
    cte_enr_insuranceagreementstatus_query = get_cte_query(
        "enr_insuranceagreementstatus",
        select_columns_enr_insuranceagreementstatus,
        "1=1",
    )
    return (
        exp.select()
        .with_(
            "int_insuranceagreement_identifier",
            cte_int_insuranceagreement_identifier_query,
        )
        .with_(
            "enr_txagreementadministrativeactivity",
            cte_enr_txagreementadministrativeactivity_query,
        )
        .with_("enr_insuranceagreementstatus", cte_enr_insuranceagreementstatus_query)
        .select(*select_columns_int_insuranceagreement_identifier_no_dts)
        .select(*select_columns_enr_txagreementadministrativeactivity_no_dts)
        .select(*select_columns_enr_insuranceagreementstatus_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_insuranceagreement_identifier")
        .join(
            "enr_txagreementadministrativeactivity",
            on="int_insuranceagreement_identifier.jt_insuranceagreement_txagreementidentifier_txagreementidentifier = enr_txagreementadministrativeactivity.txagreementadministrativeactivity_insuranceagreement_subjectid",
            join_type="LEFT",
        )
        .join(
            "enr_insuranceagreementstatus",
            on="int_insuranceagreement_identifier.insuranceagreement_id = enr_insuranceagreementstatus.insuranceagreementstatus_id",
            join_type="LEFT",
        )
        .where("1 = 0")
    )
