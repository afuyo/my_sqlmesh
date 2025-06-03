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


select_columns_int_productagreement3 = get_select_columns(
    "int_productagreement3", "sales_affinity", reduced=True
)
select_columns_int_productagreement3_no_dts = get_select_column_no_dts(
    "int_productagreement3", "sales_affinity", reduced=True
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
select_columns_int_seller2 = get_select_columns(
    "int_seller2", "sales_affinity", reduced=True
)
select_columns_int_seller2_no_dts = get_select_column_no_dts(
    "int_seller2", "sales_affinity", reduced=True
)
select_columns_int_agreement_producer2 = get_select_columns(
    "int_agreement_producer2", "sales_affinity", reduced=True
)
select_columns_int_agreement_producer2_no_dts = get_select_column_no_dts(
    "int_agreement_producer2", "sales_affinity", reduced=True
)
select_columns_int_agreement_servicer2 = get_select_columns(
    "int_agreement_servicer2", "sales_affinity", reduced=True
)
select_columns_int_agreement_servicer2_no_dts = get_select_column_no_dts(
    "int_agreement_servicer2", "sales_affinity", reduced=True
)
select_columns_meta_load_dts = generate_greatest_meta_load_dts(
    [
        "int_productagreement3",
        "int_object",
        "int_insuredobject",
        "int_seller2",
        "int_agreement_producer2",
        "int_agreement_servicer2",
    ],
    "sales_affinity",
)


@model(name="sales_affinity.int_productagreement_obt2", is_sql=True, kind="FULL")
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    cte_int_productagreement3_query = get_cte_int_query(
        "int_productagreement3",
        select_columns_int_productagreement3,
        "sales_affinity",
        "1=1",
    )
    cte_int_object_query = get_cte_int_query(
        "int_object", select_columns_int_object, "sales_affinity", "1=1"
    )
    cte_int_insuredobject_query = get_cte_int_query(
        "int_insuredobject", select_columns_int_insuredobject, "sales_affinity", "1=1"
    )
    cte_int_seller2_query = get_cte_int_query(
        "int_seller2", select_columns_int_seller2, "sales_affinity", "1=1"
    )
    cte_int_agreement_producer2_query = get_cte_int_query(
        "int_agreement_producer2",
        select_columns_int_agreement_producer2,
        "sales_affinity",
        "1=1",
    )
    cte_int_agreement_servicer2_query = get_cte_int_query(
        "int_agreement_servicer2",
        select_columns_int_agreement_servicer2,
        "sales_affinity",
        "1=1",
    )
    return (
        exp.select()
        .with_("int_productagreement3", cte_int_productagreement3_query)
        .with_("int_object", cte_int_object_query)
        .with_("int_insuredobject", cte_int_insuredobject_query)
        .with_("int_seller2", cte_int_seller2_query)
        .with_("int_agreement_producer2", cte_int_agreement_producer2_query)
        .with_("int_agreement_servicer2", cte_int_agreement_servicer2_query)
        .select(*select_columns_int_productagreement3_no_dts)
        .select(*select_columns_int_object_no_dts)
        .select(*select_columns_int_insuredobject_no_dts)
        .select(*select_columns_int_seller2_no_dts)
        .select(*select_columns_int_agreement_producer2_no_dts)
        .select(*select_columns_int_agreement_servicer2_no_dts)
        .select(*select_columns_meta_load_dts)
        .from_("int_productagreement3")
        .join(
            "int_object",
            on="int_productagreement3.coverage_coveragespecification_isbasedonspecificationid = int_object.coveragespecification_id",
            join_type="LEFT",
        )
        .join(
            "int_insuredobject",
            on="int_productagreement3.structuralcomponent_id = int_insuredobject.insuredobject_structuralcomponent_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_seller2",
            on="int_productagreement3.policyperiod_insuranceagreement_id = int_seller2.seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_agreement_producer2",
            on="int_productagreement3.policyperiod_insuranceagreement_id = int_agreement_producer2.organization_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .join(
            "int_agreement_servicer2",
            on="int_productagreement3.policyperiod_insuranceagreement_id = int_agreement_servicer2.uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid",
            join_type="LEFT",
        )
        .where("1=1")
    )
