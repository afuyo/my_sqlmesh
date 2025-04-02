from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_int_query,
)


select_columns_int_productagreement1 = get_select_columns(
    "int_productagreement1", "sales_affinity", reduced=True
)
select_columns_int_productagreement1_no_dts = get_select_column_no_dts(
    "int_productagreement1", "sales_affinity", reduced=True
)
select_columns_int_productagreement2 = get_select_columns(
    "int_productagreement2", "sales_affinity", reduced=True
)
select_columns_int_productagreement2_no_dts = get_select_column_no_dts(
    "int_productagreement2", "sales_affinity", reduced=True
)
select_columns_int_object = get_select_columns(
    "int_object", "sales_affinity", reduced=True
)
select_columns_int_object_no_dts = get_select_column_no_dts(
    "int_object", "sales_affinity", reduced=True
)
select_columns_int_insuredobject = get_select_columns(
    "int_insuredobject", "sales_affinity", reduced=True
)
select_columns_int_insuredobject_no_dts = get_select_column_no_dts(
    "int_insuredobject", "sales_affinity", reduced=True
)
select_columns_int_seller = get_select_columns(
    "int_seller", "sales_affinity", reduced=True
)
select_columns_int_seller_no_dts = get_select_column_no_dts(
    "int_seller", "sales_affinity", reduced=True
)
select_columns_int_agreement_producer = get_select_columns(
    "int_agreement_producer", "sales_affinity", reduced=True
)
select_columns_int_agreement_producer_no_dts = get_select_column_no_dts(
    "int_agreement_producer", "sales_affinity", reduced=True
)
select_columns_int_agreement_servicer = get_select_columns(
    "int_agreement_servicer", "sales_affinity", reduced=True
)
select_columns_int_agreement_servicer_no_dts = get_select_column_no_dts(
    "int_agreement_servicer", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_productagreement1",
        "int_productagreement2",
        "int_object",
        "int_insuredobject",
        "int_seller",
        "int_agreement_producer",
        "int_agreement_servicer",
    ],
    "sales_affinity",
)


@model(name="sales_affinity.int_productagreement_obt", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_productagreement1_query = get_cte_int_query(
        "int_productagreement1",
        select_columns_int_productagreement1,
        "sales_affinity",
        "1=1",
    )
    cte_int_productagreement2_query = get_cte_int_query(
        "int_productagreement2",
        select_columns_int_productagreement2,
        "sales_affinity",
        "1=1",
    )
    cte_int_object_query = get_cte_int_query(
        "int_object", select_columns_int_object, "sales_affinity", "1=1"
    )
    cte_int_insuredobject_query = get_cte_int_query(
        "int_insuredobject", select_columns_int_insuredobject, "sales_affinity", "1=1"
    )
    cte_int_seller_query = get_cte_int_query(
        "int_seller", select_columns_int_seller, "sales_affinity", "1=1"
    )
    cte_int_agreement_producer_query = get_cte_int_query(
        "int_agreement_producer",
        select_columns_int_agreement_producer,
        "sales_affinity",
        "1=1",
    )
    cte_int_agreement_servicer_query = get_cte_int_query(
        "int_agreement_servicer",
        select_columns_int_agreement_servicer,
        "sales_affinity",
        "1=1",
    )
    return (
        exp.select()
        .with_("int_productagreement1", cte_int_productagreement1_query)
        .with_("int_productagreement2", cte_int_productagreement2_query)
        .with_("int_object", cte_int_object_query)
        .with_("int_insuredobject", cte_int_insuredobject_query)
        .with_("int_seller", cte_int_seller_query)
        .with_("int_agreement_producer", cte_int_agreement_producer_query)
        .with_("int_agreement_servicer", cte_int_agreement_servicer_query)
        .select(*select_columns_int_productagreement1_no_dts)
        .select(*select_columns_int_productagreement2_no_dts)
        .select(*select_columns_int_object_no_dts)
        .select(*select_columns_int_insuredobject_no_dts)
        .select(*select_columns_int_seller_no_dts)
        .select(*select_columns_int_agreement_producer_no_dts)
        .select(*select_columns_int_agreement_servicer_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_productagreement1")
        .join(
            "int_productagreement2",
            on="int_productagreement1.policyperiod_insuranceagreement_id = int_productagreement2.structuralcomponent_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_object",
            on="int_productagreement2.coverage_coveragespecification_isbasedonspecificationid = int_object.coveragespecification_id",
            join_type="LEFT",
        )
        .join(
            "int_insuredobject",
            on="int_productagreement2.structuralcomponent_id = int_insuredobject.insuredobject_structuralcomponent_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_seller",
            on="int_productagreement1.policyperiod_insuranceagreement_id = int_seller.seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_agreement_producer",
            on="int_productagreement1.policyperiod_insuranceagreement_id = int_agreement_producer.organization_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_agreement_servicer",
            on="int_productagreement1.policyperiod_insuranceagreement_id = int_agreement_servicer.uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .where("int_productagreement2.covprem_premium_txmetasource = 'GWAFF'")
    )
