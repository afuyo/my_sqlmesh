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


@model(name="sales_affinity.int_productagreement_obt", is_sql=True, kind="FULL")

# Not supported in 3.9
# def entrypoint(evaluator: MacroEvaluator) -> str | exp.Expression:
def entrypoint(evaluator: MacroEvaluator) -> Union[str, exp.Expression]:
    select_columns_int_productagreement1 = get_select_columns(
        "int_productagreement1", "sales_affinity"
    )
    select_columns_int_productagreement1_no_dts = get_select_column_no_dts(
        "int_productagreement1", "sales_affinity"
    )
    select_columns_int_productagreement2 = get_select_columns(
        "int_productagreement2", "sales_affinity"
    )
    select_columns_int_productagreement2_no_dts = get_select_column_no_dts(
        "int_productagreement2", "sales_affinity"
    )
    select_columns_int_object = get_select_columns("int_object", "sales_affinity")
    select_columns_int_object_no_dts = get_select_column_no_dts(
        "int_object", "sales_affinity"
    )
    select_columns_int_seller = get_select_columns("int_seller", "sales_affinity")
    select_columns_int_seller_no_dts = get_select_column_no_dts(
        "int_seller", "sales_affinity"
    )
    select_columns_int_agreement_producer = get_select_columns(
        "int_agreement_producer", "sales_affinity"
    )
    select_columns_int_agreement_producer_no_dts = get_select_column_no_dts(
        "int_agreement_producer", "sales_affinity"
    )
    select_columns_int_agreement_servicer = get_select_columns(
        "int_agreement_servicer", "sales_affinity"
    )
    select_columns_int_agreement_servicer_no_dts = get_select_column_no_dts(
        "int_agreement_servicer", "sales_affinity"
    )

    # -----start of manual additions dec 12th 2024

    select_columns_int_productagreement1 = [
        "insuranceagreement_id::VARCHAR as insuranceagreement_id",
        "insuranceagreement_identifier::VARCHAR as insuranceagreement_identifier",
        "insuranceagreement_version::VARCHAR as insuranceagreement_version",
        "insuranceagreement_typename::VARCHAR as insuranceagreement_typename",
        "insuranceagreement_effectiveperiodstart::VARCHAR as insuranceagreement_effectiveperiodstart",
        "insuranceagreement_effectiveperiodend::VARCHAR as insuranceagreement_effectiveperiodend",
        "insuranceagreement_txmetasource:: VARCHAR as insuranceagreement_txmetasource",
        "insuranceagreement_txmetasourcekey:: VARCHAR as insuranceagreement_txmetasourcekey",
        "insuranceagreement_txmetachange:: VARCHAR as insuranceagreement_txmetachange",
        "policyterm_insuranceagreement_id:: VARCHAR as policyterm_insuranceagreement_id",
        "policyterm_insuranceagreement_insuranceagreement_includingagreementid::VARCHAR as policyterm_insuranceagreement_insuranceagreement_includingagreementid",
        "policyterm_premium_insuranceagreement_providingagreementbaseid::VARCHAR as policyterm_premium_insuranceagreement_providingagreementbaseid",
        "policyterm_insuranceagreement_identifier::VARCHAR as policyterm_insuranceagreement_identifier",
        "policyterm_insuranceagreement_version::VARCHAR as policyterm_insuranceagreement_version",
        "policyterm_insuranceagreement_typename::VARCHAR as policyterm_insuranceagreement_typename",
        "policyterm_insuranceagreement_effectiveperiodstart::VARCHAR as policyterm_insuranceagreement_effectiveperiodstart",
        "policyterm_insuranceagreement_effectiveperiodend::VARCHAR as policyterm_insuranceagreement_effectiveperiodend",
        "policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid::VARCHAR as policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid",
        "policyterm_insuranceagreement_txmetachange::VARCHAR as policyterm_insuranceagreement_txmetachange",
        "policyterm_premium_amount::DOUBLE as policyterm_premium_amount",
        "policyterm_premium_amountcurrency::VARCHAR as policyterm_premium_amountcurrency",
        "policyterm_premium_description::VARCHAR as policyterm_premium_description",
        "policyterm_premium_creationdatetime::VARCHAR as policyterm_premium_creationdatetime",
        "policyterm_premium_txmetachange::VARCHAR as policyterm_premium_txmetachange",
        "policyterm_premiumprovisionspecification_kindofelementname::VARCHAR as policyterm_premiumprovisionspecification_kindofelementname",
        "policyterm_premiumprovisionspecification_txmetachange::VARCHAR as policyterm_premiumprovisionspecification_txmetachange",
        "policyperiod_insuranceagreement_id::VARCHAR as policyperiod_insuranceagreement_id",
        "policyperiod_insuranceagreement_insuranceagreement_includingagreementid::VARCHAR as policyperiod_insuranceagreement_insuranceagreement_includingagreementid",
        "policyperiod_insuranceagreement_identifier::VARCHAR as policyperiod_insuranceagreement_identifier",
        "policyperiod_insuranceagreement_version::VARCHAR as policyperiod_insuranceagreement_version",
        "policyperiod_insuranceagreement_typename::VARCHAR as policyperiod_insuranceagreement_typename",
        "policyperiod_insuranceagreement_effectiveperiodstart::VARCHAR as policyperiod_insuranceagreement_effectiveperiodstart",
        "policyperiod_insuranceagreement_effectiveperiodend::VARCHAR as policyperiod_insuranceagreement_effectiveperiodend",
        "policyperiod_insuranceagreement_creationdatetime::VARCHAR as policyperiod_insuranceagreement_creationdatetime",
        "policyperiod_insuranceagreement_renewalindicator::BOOLEAN as policyperiod_insuranceagreement_renewalindicator",
        "policyperiod_insuranceagreement_txmetachange::VARCHAR as policyperiod_insuranceagreement_txmetachange",
        "insuranceagreementstatus_id::VARCHAR as insuranceagreementstatus_id",
        "insuranceagreementstatus_insuranceagreement_owningagreementbaseid::VARCHAR as insuranceagreementstatus_insuranceagreement_owningagreementbaseid",
        "insuranceagreementstatus_code::VARCHAR as insuranceagreementstatus_code",
        "insuranceagreementstatus_name::VARCHAR as insuranceagreementstatus_name",
        "insuranceagreementstatus_reason::VARCHAR as insuranceagreementstatus_reason",
        "insuranceagreementstatus_creationdatetime::VARCHAR as insuranceagreementstatus_creationdatetime",
        "insuranceagreementstatus_effectivedatetime::VARCHAR as insuranceagreementstatus_effectivedatetime",
        "insuranceagreementstatus_txmetasourceeventtime::VARCHAR as insuranceagreementstatus_txmetasourceeventtime",
        "insuranceagreementstatus_txmetachange::VARCHAR as insuranceagreementstatus_txmetachange",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]

    select_columns_int_productagreement1_no_dts = [
        "insuranceagreement_id::VARCHAR as insuranceagreement_id",
        "insuranceagreement_identifier::VARCHAR as insuranceagreement_identifier",
        "insuranceagreement_version::VARCHAR as insuranceagreement_version",
        "insuranceagreement_typename::VARCHAR as insuranceagreement_typename",
        "insuranceagreement_effectiveperiodstart::VARCHAR as insuranceagreement_effectiveperiodstart",
        "insuranceagreement_effectiveperiodend::VARCHAR as insuranceagreement_effectiveperiodend",
        "insuranceagreement_txmetasource:: VARCHAR as insuranceagreement_txmetasource",
        "insuranceagreement_txmetasourcekey:: VARCHAR as insuranceagreement_txmetasourcekey",
        "insuranceagreement_txmetachange:: VARCHAR as insuranceagreement_txmetachange",
        "policyterm_insuranceagreement_id:: VARCHAR as policyterm_insuranceagreement_id",
        "policyterm_insuranceagreement_insuranceagreement_includingagreementid::VARCHAR as policyterm_insuranceagreement_insuranceagreement_includingagreementid",
        "policyterm_premium_insuranceagreement_providingagreementbaseid::VARCHAR as policyterm_premium_insuranceagreement_providingagreementbaseid",
        "policyterm_insuranceagreement_identifier::VARCHAR as policyterm_insuranceagreement_identifier",
        "policyterm_insuranceagreement_version::VARCHAR as policyterm_insuranceagreement_version",
        "policyterm_insuranceagreement_typename::VARCHAR as policyterm_insuranceagreement_typename",
        "policyterm_insuranceagreement_effectiveperiodstart::VARCHAR as policyterm_insuranceagreement_effectiveperiodstart",
        "policyterm_insuranceagreement_effectiveperiodend::VARCHAR as policyterm_insuranceagreement_effectiveperiodend",
        "policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid::VARCHAR as policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid",
        "policyterm_insuranceagreement_txmetachange::VARCHAR as policyterm_insuranceagreement_txmetachange",
        "policyterm_premium_amount::DOUBLE as policyterm_premium_amount",
        "policyterm_premium_amountcurrency::VARCHAR as policyterm_premium_amountcurrency",
        "policyterm_premium_description::VARCHAR as policyterm_premium_description",
        "policyterm_premium_creationdatetime::VARCHAR as policyterm_premium_creationdatetime",
        "policyterm_premium_txmetachange::VARCHAR as policyterm_premium_txmetachange",
        "policyterm_premiumprovisionspecification_kindofelementname::VARCHAR as policyterm_premiumprovisionspecification_kindofelementname",
        "policyterm_premiumprovisionspecification_txmetachange::VARCHAR as policyterm_premiumprovisionspecification_txmetachange",
        "policyperiod_insuranceagreement_id::VARCHAR as policyperiod_insuranceagreement_id",
        "policyperiod_insuranceagreement_insuranceagreement_includingagreementid::VARCHAR as policyperiod_insuranceagreement_insuranceagreement_includingagreementid",
        "policyperiod_insuranceagreement_identifier::VARCHAR as policyperiod_insuranceagreement_identifier",
        "policyperiod_insuranceagreement_version::VARCHAR as policyperiod_insuranceagreement_version",
        "policyperiod_insuranceagreement_typename::VARCHAR as policyperiod_insuranceagreement_typename",
        "policyperiod_insuranceagreement_effectiveperiodstart::VARCHAR as policyperiod_insuranceagreement_effectiveperiodstart",
        "policyperiod_insuranceagreement_effectiveperiodend::VARCHAR as policyperiod_insuranceagreement_effectiveperiodend",
        "policyperiod_insuranceagreement_creationdatetime::VARCHAR as policyperiod_insuranceagreement_creationdatetime",
        "policyperiod_insuranceagreement_renewalindicator::BOOLEAN as policyperiod_insuranceagreement_renewalindicator",
        "policyperiod_insuranceagreement_txmetachange::VARCHAR as policyperiod_insuranceagreement_txmetachange",
        "insuranceagreementstatus_id::VARCHAR as insuranceagreementstatus_id",
        "insuranceagreementstatus_insuranceagreement_owningagreementbaseid::VARCHAR as insuranceagreementstatus_insuranceagreement_owningagreementbaseid",
        "insuranceagreementstatus_code::VARCHAR as insuranceagreementstatus_code",
        "insuranceagreementstatus_name::VARCHAR as insuranceagreementstatus_name",
        "insuranceagreementstatus_reason::VARCHAR as insuranceagreementstatus_reason",
        "insuranceagreementstatus_creationdatetime::VARCHAR as insuranceagreementstatus_creationdatetime",
        "insuranceagreementstatus_effectivedatetime::VARCHAR as insuranceagreementstatus_effectivedatetime",
        "insuranceagreementstatus_txmetasourceeventtime::VARCHAR as insuranceagreementstatus_txmetasourceeventtime",
        "insuranceagreementstatus_txmetachange::VARCHAR as insuranceagreementstatus_txmetachange",
    ]

    select_columns_int_productagreement2 = [
        "structuralcomponent_id::VARCHAR as structuralcomponent_id",
        "structuralcomponent_insuranceagreement_includingagreementbaseid::VARCHAR as structuralcomponent_insuranceagreement_includingagreementbaseid",
        "structuralcomponent_identifier::VARCHAR as structuralcomponent_identifier",
        "structuralcomponent_name::VARCHAR as structuralcomponent_name",
        "structuralcomponent_txtypecode::VARCHAR as structuralcomponent_txtypecode",
        "structuralcomponent_txmetachange::VARCHAR as structuralcomponent_txmetachange",
        "coverage_id::VARCHAR as coverage_id",
        "coverage_structuralcomponent_includingagreementbaseid::VARCHAR as coverage_structuralcomponent_includingagreementbaseid",
        "coverage_coveragespecification_isbasedonspecificationid::VARCHAR as coverage_coveragespecification_isbasedonspecificationid",
        "coverage_identifier::VARCHAR as coverage_identifier",
        "coverage_txtypecode::VARCHAR as coverage_txtypecode",
        "coverage_txmetachange::VARCHAR as coverage_txmetachange",
        "covprem_premium_coverage_providingagreementbaseid::VARCHAR as covprem_premium_coverage_providingagreementbaseid",
        "covprem_premium_amount::DOUBLE as covprem_premium_amount",
        "covprem_premium_amountcurrency::VARCHAR as covprem_premium_amountcurrency",
        "covprem_premium_description::VARCHAR as covprem_premium_description",
        "covprem_premium_creationdatetime::VARCHAR as covprem_premium_creationdatetime",
        "covprem_premium_txmetasourceeventtime::VARCHAR as covprem_premium_txmetasourceeventtime",
        "covprem_premium_txmetasource::VARCHAR as covprem_premium_txmetasource",
        "covprem_premium_txmetachange::VARCHAR as covprem_premium_txmetachange",
        "covprem_premiumprovisionspecification_name::VARCHAR as covprem_premiumprovisionspecification_name",
        "covprem_premiumprovisionspecification_txmetachange::VARCHAR as covprem_premiumprovisionspecification_txmetachange",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]

    select_columns_int_productagreement2_no_dts = [
        "structuralcomponent_id::VARCHAR as structuralcomponent_id",
        "structuralcomponent_insuranceagreement_includingagreementbaseid::VARCHAR as structuralcomponent_insuranceagreement_includingagreementbaseid",
        "structuralcomponent_identifier::VARCHAR as structuralcomponent_identifier",
        "structuralcomponent_name::VARCHAR as structuralcomponent_name",
        "structuralcomponent_txtypecode::VARCHAR as structuralcomponent_txtypecode",
        "structuralcomponent_txmetachange::VARCHAR as structuralcomponent_txmetachange",
        "coverage_id::VARCHAR as coverage_id",
        "coverage_structuralcomponent_includingagreementbaseid::VARCHAR as coverage_structuralcomponent_includingagreementbaseid",
        "coverage_coveragespecification_isbasedonspecificationid::VARCHAR as coverage_coveragespecification_isbasedonspecificationid",
        "coverage_identifier::VARCHAR as coverage_identifier",
        "coverage_txtypecode::VARCHAR as coverage_txtypecode",
        "coverage_txmetachange::VARCHAR as coverage_txmetachange",
        "covprem_premium_coverage_providingagreementbaseid::VARCHAR as covprem_premium_coverage_providingagreementbaseid",
        "covprem_premium_amount::DOUBLE as covprem_premium_amount",
        "covprem_premium_amountcurrency::VARCHAR as covprem_premium_amountcurrency",
        "covprem_premium_description::VARCHAR as covprem_premium_description",
        "covprem_premium_creationdatetime::VARCHAR as covprem_premium_creationdatetime",
        "covprem_premium_txmetasourceeventtime::VARCHAR as covprem_premium_txmetasourceeventtime",
        "covprem_premium_txmetasource::VARCHAR as covprem_premium_txmetasource",
        "covprem_premium_txmetachange::VARCHAR as covprem_premium_txmetachange",
        "covprem_premiumprovisionspecification_name::VARCHAR as covprem_premiumprovisionspecification_name",
        "covprem_premiumprovisionspecification_txmetachange::VARCHAR as covprem_premiumprovisionspecification_txmetachange",
    ]

    select_columns_int_object = [
        "coveragespecification_id::VARCHAR as coveragespecification_id",
        "coveragespecification_name::VARCHAR as coveragespecification_name",
        "coveragespecification_productcode::VARCHAR as coveragespecification_productcode",
        "coveragespecification_txmetachange::VARCHAR as coveragespecification_txmetachange",
        "productspecification_id::VARCHAR as productspecification_id",
        "productspecification_kindofelementname::VARCHAR as productspecification_kindofelementname",
        "productspecification_productcode::VARCHAR as productspecification_productcode",
        "productspecification_txmetachange::VARCHAR as productspecification_txmetachange",
        "productassociation_productspecification_includingproductspecificationbaseid::VARCHAR as productassociation_productspecification_includingproductspecificationbaseid",
        "productassociation_coveragespecification_associatedproductspecificationbaseid::VARCHAR as productassociation_coveragespecification_associatedproductspecificationbaseid",
        "productassociation_txmetachange::VARCHAR as productassociation_txmetachange",
        "confproduct_productassociation_productspecification_associatedproductspecificationbaseid::VARCHAR as confproduct_productassociation_productspecification_associatedproductspecificationbaseid",
        "confproduct_productassociation_txmetachange::VARCHAR as confproduct_productassociation_txmetachange",
        "confproduct_productspecification_name::VARCHAR as confproduct_productspecification_name",
        "confproduct_productspecification_kindofelementname::VARCHAR as confproduct_productspecification_kindofelementname",
        "confproduct_productspecification_productcode::VARCHAR as confproduct_productspecification_productcode",
        "confproduct_productspecification_txtypecode::VARCHAR as confproduct_productspecification_txtypecode",
        "confproduct_productspecification_marketableperiodstart::VARCHAR as confproduct_productspecification_marketableperiodstart",
        "confproduct_productspecification_marketableperiodstartlocal::TIMESTAMP(6) as confproduct_productspecification_marketableperiodstartlocal",
        "confproduct_productspecification_version::VARCHAR as confproduct_productspecification_version",
        "confproduct_productspecification_txmetachange::VARCHAR as confproduct_productspecification_txmetachange",
        "categorymembership_id::VARCHAR as categorymembership_id",
        "categorymembership_productspecification_categorizedsubjectid::VARCHAR as categorymembership_productspecification_categorizedsubjectid",
        "categorymembership_category_includingcategoryid::VARCHAR as categorymembership_category_includingcategoryid",
        "categorymembership_creationdatetime::VARCHAR as categorymembership_creationdatetime",
        "categorymembership_txmetachange::VARCHAR as categorymembership_txmetachange",
        "category_id::VARCHAR as category_id",
        "category_name::VARCHAR as category_name",
        "category_txmetachange::VARCHAR as category_txmetachange",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]

    select_columns_int_object_no_dts = [
        "coveragespecification_id::VARCHAR as coveragespecification_id",
        "coveragespecification_name::VARCHAR as coveragespecification_name",
        "coveragespecification_productcode::VARCHAR as coveragespecification_productcode",
        "coveragespecification_txmetachange::VARCHAR as coveragespecification_txmetachange",
        "productspecification_id::VARCHAR as productspecification_id",
        "productspecification_kindofelementname::VARCHAR as productspecification_kindofelementname",
        "productspecification_productcode::VARCHAR as productspecification_productcode",
        "productspecification_txmetachange::VARCHAR as productspecification_txmetachange",
        "productassociation_productspecification_includingproductspecificationbaseid::VARCHAR as productassociation_productspecification_includingproductspecificationbaseid",
        "productassociation_coveragespecification_associatedproductspecificationbaseid::VARCHAR as productassociation_coveragespecification_associatedproductspecificationbaseid",
        "productassociation_txmetachange::VARCHAR as productassociation_txmetachange",
        "confproduct_productassociation_productspecification_associatedproductspecificationbaseid::VARCHAR as confproduct_productassociation_productspecification_associatedproductspecificationbaseid",
        "confproduct_productassociation_txmetachange::VARCHAR as confproduct_productassociation_txmetachange",
        "confproduct_productspecification_name::VARCHAR as confproduct_productspecification_name",
        "confproduct_productspecification_kindofelementname::VARCHAR as confproduct_productspecification_kindofelementname",
        "confproduct_productspecification_productcode::VARCHAR as confproduct_productspecification_productcode",
        "confproduct_productspecification_txtypecode::VARCHAR as confproduct_productspecification_txtypecode",
        "confproduct_productspecification_marketableperiodstart::VARCHAR as confproduct_productspecification_marketableperiodstart",
        "confproduct_productspecification_marketableperiodstartlocal::TIMESTAMP(6) as confproduct_productspecification_marketableperiodstartlocal",
        "confproduct_productspecification_version::VARCHAR as confproduct_productspecification_version",
        "confproduct_productspecification_txmetachange::VARCHAR as confproduct_productspecification_txmetachange",
        "categorymembership_id::VARCHAR as categorymembership_id",
        "categorymembership_productspecification_categorizedsubjectid::VARCHAR as categorymembership_productspecification_categorizedsubjectid",
        "categorymembership_category_includingcategoryid::VARCHAR as categorymembership_category_includingcategoryid",
        "categorymembership_creationdatetime::VARCHAR as categorymembership_creationdatetime",
        "categorymembership_txmetachange::VARCHAR as categorymembership_txmetachange",
        "category_id::VARCHAR as category_id",
        "category_name::VARCHAR as category_name",
        "category_txmetachange::VARCHAR as category_txmetachange",
    ]

    select_columns_int_seller = [
        "seller_partyroleinagreement_id::VARCHAR as seller_partyroleinagreement_id",
        "seller_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "seller_partyroleinagreement_partyroleinagreementkind::VARCHAR as seller_partyroleinagreement_partyroleinagreementkind",
        "seller_partyroleinagreement_txmetachange::VARCHAR as seller_partyroleinagreement_txmetachange",
        "seller_party_id::VARCHAR as seller_party_id",
        "seller_party_partykind::VARCHAR as seller_party_partykind",
        "seller_party_txmetachange::VARCHAR as seller_party_txmetachange",
        "seller_partyname_id::VARCHAR as seller_partyname_id",
        "seller_partyname_fullname::VARCHAR as seller_partyname_fullname",
        "seller_partyname_txmetachange::VARCHAR as seller_partyname_txmetachange",
        "seller_country_id::VARCHAR as seller_country_id",
        "seller_country_name::VARCHAR as seller_country_name",
        "seller_country_txmetachange::VARCHAR as seller_country_txmetachange",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    select_columns_int_seller_no_dts = [
        "seller_partyroleinagreement_id::VARCHAR as seller_partyroleinagreement_id",
        "seller_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as seller_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "seller_partyroleinagreement_partyroleinagreementkind::VARCHAR as seller_partyroleinagreement_partyroleinagreementkind",
        "seller_partyroleinagreement_txmetachange::VARCHAR as seller_partyroleinagreement_txmetachange",
        "seller_party_id::VARCHAR as seller_party_id",
        "seller_party_partykind::VARCHAR as seller_party_partykind",
        "seller_party_txmetachange::VARCHAR as seller_party_txmetachange",
        "seller_partyname_id::VARCHAR as seller_partyname_id",
        "seller_partyname_fullname::VARCHAR as seller_partyname_fullname",
        "seller_partyname_txmetachange::VARCHAR as seller_partyname_txmetachange",
        "seller_country_id::VARCHAR as seller_country_id",
        "seller_country_name::VARCHAR as seller_country_name",
        "seller_country_txmetachange::VARCHAR as seller_country_txmetachange",
    ]

    select_columns_int_agreement_producer = [
        "organization_partyroleinagreement_id::VARCHAR as organization_partyroleinagreement_id",
        "organization_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as organization_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "organization_partyroleinagreement_partyroleinagreementkind::VARCHAR as organization_partyroleinagreement_partyroleinagreementkind",
        "organization_partyroleinagreement_txmetachange::VARCHAR as organization_partyroleinagreement_txmetachange",
        "organization_party_id::VARCHAR as organization_party_id",
        "organization_party_partykind::VARCHAR as organization_party_partykind",
        "organization_party_txmetachange::VARCHAR as organization_party_txmetachange",
        "organization_partyname_id::VARCHAR as organization_partyname_id",
        "organization_partyname_fullname::VARCHAR as organization_partyname_fullname",
        "organization_partyname_txmetachange::VARCHAR as organization_partyname_txmetachange",
        "organization_party_txorganizationidentifier_referencedassignedidentifierid::VARCHAR as organization_party_txorganizationidentifier_referencedassignedidentifierid",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    select_columns_int_agreement_producer_no_dts = [
        "organization_partyroleinagreement_id::VARCHAR as organization_partyroleinagreement_id",
        "organization_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as organization_partyroleinagreement_insuranceagreement_includingagreementbaseid",
        "organization_partyroleinagreement_partyroleinagreementkind::VARCHAR as organization_partyroleinagreement_partyroleinagreementkind",
        "organization_partyroleinagreement_txmetachange::VARCHAR as organization_partyroleinagreement_txmetachange",
        "organization_party_id::VARCHAR as organization_party_id",
        "organization_party_partykind::VARCHAR as organization_party_partykind",
        "organization_party_txmetachange::VARCHAR as organization_party_txmetachange",
        "organization_partyname_id::VARCHAR as organization_partyname_id",
        "organization_partyname_fullname::VARCHAR as organization_partyname_fullname",
        "organization_partyname_txmetachange::VARCHAR as organization_partyname_txmetachange",
        "organization_party_txorganizationidentifier_referencedassignedidentifierid::VARCHAR as organization_party_txorganizationidentifier_referencedassignedidentifierid",
    ]

    select_columns_int_agreement_servicer = [
        "uwcompany_partyroleinagreement_id::VARCHAR as uwcompany_partyroleinagreement_id",
        "uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid ",
        "uwcompany_partyroleinagreement_partyroleinagreementkind::VARCHAR as uwcompany_partyroleinagreement_partyroleinagreementkind",
        "uwcompany_partyroleinagreement_txmetachange::VARCHAR as uwcompany_partyroleinagreement_txmetachange",
        "uwcompany_party_id::VARCHAR as uwcompany_party_id",
        "uwcompany_party_partykind::VARCHAR as uwcompany_party_partykind",
        "uwcompany_party_txmetachange::VARCHAR as uwcompany_party_txmetachange",
        "uwcompany_partyname_id::VARCHAR as uwcompany_partyname_id",
        "uwcompany_partyname_fullname::VARCHAR as uwcompany_partyname_fullname",
        "uwcompany_partyname_txmetachange::VARCHAR as uwcompany_partyname_txmetachange",
        "meta_load_dts::TIMESTAMP(6) as meta_load_dts",
    ]
    select_columns_int_agreement_servicer_no_dts = [
        "uwcompany_partyroleinagreement_id::VARCHAR as uwcompany_partyroleinagreement_id",
        "uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid::VARCHAR as uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid ",
        "uwcompany_partyroleinagreement_partyroleinagreementkind::VARCHAR as uwcompany_partyroleinagreement_partyroleinagreementkind",
        "uwcompany_partyroleinagreement_txmetachange::VARCHAR as uwcompany_partyroleinagreement_txmetachange",
        "uwcompany_party_id::VARCHAR as uwcompany_party_id",
        "uwcompany_party_partykind::VARCHAR as uwcompany_party_partykind",
        "uwcompany_party_txmetachange::VARCHAR as uwcompany_party_txmetachange",
        "uwcompany_partyname_id::VARCHAR as uwcompany_partyname_id",
        "uwcompany_partyname_fullname::VARCHAR as uwcompany_partyname_fullname",
        "uwcompany_partyname_txmetachange::VARCHAR as uwcompany_partyname_txmetachange",
    ]

    # ------     end of manual additions

    select_columns_meta_load_dts = generate_greatest_meta_load_dts(
        [
            "int_productagreement1",
            "int_productagreement2",
            "int_object",
            "int_seller",
            "int_agreement_producer",
            "int_agreement_servicer",
        ],
        "sales_affinity",
    )
    cte_int_productagreement1_query = get_cte_query(
        "int_productagreement1", select_columns_int_productagreement1
    )
    cte_int_productagreement2_query = get_cte_query(
        "int_productagreement2", select_columns_int_productagreement2, "1=1"
    )
    cte_int_object_query = get_cte_query("int_object", select_columns_int_object, "1=1")
    cte_int_seller_query = get_cte_query("int_seller", select_columns_int_seller, "1=1")
    cte_int_agreement_producer_query = get_cte_query(
        "int_agreement_producer", select_columns_int_agreement_producer, "1=1"
    )
    cte_int_agreement_servicer_query = get_cte_query(
        "int_agreement_servicer", select_columns_int_agreement_servicer, "1=1"
    )
    return (
        exp.select()
        .with_("int_productagreement1", cte_int_productagreement1_query)
        .with_("int_productagreement2", cte_int_productagreement2_query)
        .with_("int_object", cte_int_object_query)
        .with_("int_seller", cte_int_seller_query)
        .with_("int_agreement_producer", cte_int_agreement_producer_query)
        .with_("int_agreement_servicer", cte_int_agreement_servicer_query)
        .select(*select_columns_int_productagreement1_no_dts)
        .select(*select_columns_int_productagreement2_no_dts)
        .select(*select_columns_int_object_no_dts)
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
        .where("1 = 1")
    )
