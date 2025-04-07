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


# Driving table select columns
select_columns_int_product_agreement = get_select_columns(
    "int_product_agreement", "sales", reduced=True
)
select_columns_int_product_agreement_no_dts = get_select_column_no_dts(
    "int_product_agreement", "sales", reduced=True
)


select_columns__int_jt_product_premium = get_select_columns(
    "_int_jt_product_premium", "sales", reduced=True
)
select_columns__int_jt_product_premium_no_dts = get_select_column_no_dts(
    "_int_jt_product_premium", "sales", reduced=True
)

select_columns__int_customer = get_select_columns(
    "_int_customer", "sales", reduced=True
)
select_columns__int_customer_no_dts = get_select_column_no_dts(
    "_int_customer", "sales", reduced=True
)

select_columns__int_seller = get_select_columns("_int_seller", "sales", reduced=True)
select_columns__int_seller_no_dts = get_select_column_no_dts(
    "_int_seller", "sales", reduced=True
)

select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_product_agreement",
        "_int_jt_product_premium",
        "_int_customer",
        "_int_seller",
    ],
    "sales",
)


@model(name="sales.int_product_obt", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_product_agreement_query = get_cte_query(
        "int_product_agreement", select_columns_int_product_agreement
    )
    cte__int_jt_product_premium_query = get_cte_query(
        "_int_jt_product_premium", select_columns__int_jt_product_premium, "1=0"
    )
    cte__int_customer_query = get_cte_query(
        "_int_customer", select_columns__int_customer, "1=0"
    )
    cte__int_seller_query = get_cte_query(
        "_int_seller", select_columns__int_seller, "1=0"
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
        .where("1 = 0")
    )
