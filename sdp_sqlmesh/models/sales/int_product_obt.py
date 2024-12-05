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

select_columns_int_product_agreement = get_select_columns(
    "int_product_agreement", "sales"
)
# print(select_columns_int_product_agreement)
select_columns_int_product_agreement_no_dts = get_select_column_no_dts(
    "int_product_agreement", "sales"
)
select_columns__int_jt_product_premium = get_select_columns(
    "_int_jt_product_premium", "sales"
)
# print(select_columns__int_jt_product_premium)
select_columns__int_jt_product_premium_no_dts = get_select_column_no_dts(
    "_int_jt_product_premium", "sales"
)

select_columns__int_customer = get_select_columns("_int_customer", "sales")
# print(select_columns__int_customer)
select_columns__int_customer_no_dts = get_select_column_no_dts("_int_customer", "sales")
select_columns__int_seller = get_select_columns("_int_seller", "sales")
# print(select_columns__int_seller)
select_columns__int_seller_no_dts = get_select_column_no_dts("_int_seller", "sales")


@model(name="sales.int_product_obt", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    # select_columns_int_product_agreement = get_select_columns(
    #     "int_product_agreement", "sales"
    # )
    select_columns_int_product_agreement = [
        "insuranceagreement_id::VARCHAR as insuranceagreement_id",
        "insuranceagreement_version::VARCHAR as insuranceagreement_version",
        "insuranceagreement_productspecification_isbasedonspecificationid::VARCHAR as insuranceagreement_productspecification_isbasedonspecificationid",
        "insuranceagreementstatus_txmetasourceeventtime::VARCHAR as insuranceagreementstatus_txmetasourceeventtime",
        "insuranceagreement_effectiveperiodstart::VARCHAR as insuranceagreement_effectiveperiodstart",
        "insuranceagreement_effectiveperiodend::VARCHAR as insuranceagreement_effectiveperiodend",
        "insuranceagreement_identifier::VARCHAR as insuranceagreement_identifier",
        "insuranceagreement_txtypecode::VARCHAR as insuranceagreement_txtypecode",
        "insuranceagreement_typename::VARCHAR as insuranceagreement_typename",
        "insuranceagreementstatus_name::VARCHAR as insuranceagreementstatus_name",
        "insuranceagreementstatus_code::VARCHAR as insuranceagreementstatus_code",
        "insuranceagreement_description::VARCHAR as insuranceagreement_description",
        "txagreementadministrativeactivity_description::VARCHAR as txagreementadministrativeactivity_description",
        "txagreementadministrativeactivity_txtypecode::VARCHAR as txagreementadministrativeactivity_txtypecode",
        "txagreementadministrativeactivity_typename::VARCHAR as txagreementadministrativeactivity_typename",
        "txagreementadministrativeactivity_id::VARCHAR as txagreementadministrativeactivity_id",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    # select_columns_int_product_agreement_no_dts = get_select_column_no_dts(
    #     "int_product_agreement", "sales"
    # )
    select_columns_int_product_agreement_no_dts = [
        "insuranceagreement_id::VARCHAR as insuranceagreement_id",
        "insuranceagreement_version::VARCHAR as insuranceagreement_version",
        "insuranceagreement_productspecification_isbasedonspecificationid::VARCHAR as insuranceagreement_productspecification_isbasedonspecificationid",
        "insuranceagreementstatus_txmetasourceeventtime::VARCHAR as insuranceagreementstatus_txmetasourceeventtime",
        "insuranceagreement_effectiveperiodstart::VARCHAR as insuranceagreement_effectiveperiodstart",
        "insuranceagreement_effectiveperiodend::VARCHAR as insuranceagreement_effectiveperiodend",
        "insuranceagreement_identifier::VARCHAR as insuranceagreement_identifier",
        "insuranceagreement_txtypecode::VARCHAR as insuranceagreement_txtypecode",
        "insuranceagreementstatus_name::VARCHAR as insuranceagreementstatus_name",
        "insuranceagreementstatus_code::VARCHAR as insuranceagreementstatus_code",
        "insuranceagreement_description::VARCHAR as insuranceagreement_description",
        "txagreementadministrativeactivity_description::VARCHAR as txagreementadministrativeactivity_description",
        "txagreementadministrativeactivity_txtypecode::VARCHAR as txagreementadministrativeactivity_txtypecode",
        "txagreementadministrativeactivity_typename::VARCHAR as txagreementadministrativeactivity_typename",
        "txagreementadministrativeactivity_id::VARCHAR as txagreementadministrativeactivity_id",
        "insuranceagreement_typename::VARCHAR as insuranceagreement_typename",
    ]
    # select_columns__int_jt_product_premium = get_select_columns(
    #    "_int_jt_product_premium", "sales"
    # )
    select_columns__int_jt_product_premium = [
        "_jt_insuranceagreement_premium_insuranceagreement::VARCHAR as _jt_insuranceagreement_premium_insuranceagreement",
        "_jt_insuranceagreement_premium_premium::VARCHAR as _jt_insuranceagreement_premium_premium",
        "_premium_typename::VARCHAR as _premium_typename",
        "_premium_txtypecode::VARCHAR as _premium_txtypecode",
        "_premium_amount::DOUBLE as _premium_amount",
        "_premium_id::VARCHAR as _premium_id",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    # select_columns__int_jt_product_premium_no_dts = get_select_column_no_dts(
    #     "_int_jt_product_premium", "sales"
    # )
    select_columns__int_jt_product_premium_no_dts = [
        "_jt_insuranceagreement_premium_insuranceagreement::VARCHAR as _jt_insuranceagreement_premium_insuranceagreement",
        "_jt_insuranceagreement_premium_premium::VARCHAR as _jt_insuranceagreement_premium_premium",
        "_premium_typename::VARCHAR as _premium_typename",
        "_premium_txtypecode::VARCHAR as _premium_txtypecode",
        "_premium_amount::DOUBLE as _premium_amount",
        "_premium_id::VARCHAR as _premium_id",
    ]
    # select_columns__int_customer = get_select_columns("_int_customer", "sales")
    select_columns__int_customer = [
        "customer_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as customer_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "customer_partyname_fullname::VARCHAR as customer_partyname_fullname",
        "customer_party_id::VARCHAR as customer_party_id",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    # select_columns__int_customer_no_dts = get_select_column_no_dts(
    #    "_int_customer", "sales"
    # )
    select_columns__int_customer_no_dts = [
        "customer_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as customer_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "customer_partyname_fullname::VARCHAR as customer_partyname_fullname",
        "customer_party_id::VARCHAR as customer_party_id",
    ]
    # select_columns__int_seller = get_select_columns("_int_seller", "sales")
    select_columns__int_seller = [
        "seller_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "seller_partyname_fullname::VARCHAR as seller_partyname_fullname",
        "seller_group_id::VARCHAR as seller_group_id",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    select_columns__int_seller_no_dts = [
        "seller_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "seller_partyname_fullname::VARCHAR as seller_partyname_fullname",
        "seller_group_id::VARCHAR as seller_group_id",
    ]
    # select_columns__int_seller_no_dts = get_select_column_no_dts("_int_seller", "sales")
    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        [
            "int_product_agreement",
            "_int_jt_product_premium",
            "_int_customer",
            "_int_seller",
        ],
        "sales",
    )
    cte_int_product_agreement_query = get_cte_query(
        "int_product_agreement", select_columns_int_product_agreement
    )
    cte__int_jt_product_premium_query = get_cte_query(
        "_int_jt_product_premium", select_columns__int_jt_product_premium, "1=1"
    )
    cte__int_customer_query = get_cte_query(
        "_int_customer", select_columns__int_customer, "1=1"
    )
    cte__int_seller_query = get_cte_query(
        "_int_seller", select_columns__int_seller, "1=1"
    )
    return (
        exp.select()
        .with_("int_product_agreement", cte_int_product_agreement_query)
        .with_("_int_jt_product_premium", cte__int_jt_product_premium_query)
        .with_("_int_customer", cte__int_customer_query)
        .with_("_int_seller", cte__int_seller_query)
        .select(*select_columns_int_product_agreement_no_dts)
        .select(*select_columns__int_jt_product_premium_no_dts)
        .select(*select_columns__int_customer_no_dts)
        .select(*select_columns__int_seller_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_product_agreement")
        .join(
            "_int_jt_product_premium",
            on="int_product_agreement.insuranceagreement_id = _int_jt_product_premium._jt_insuranceagreement_premium_insuranceagreement",
            join_type="LEFT",
        )
        .join(
            "_int_customer",
            on="int_product_agreement.insuranceagreement_id = _int_customer.customer_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "_int_seller",
            on="int_product_agreement.insuranceagreement_id = _int_seller.seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .where("1 = 1")
    )
