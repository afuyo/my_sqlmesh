MODEL (
  name sales_affinity.int_productagreement_inforce_stream5423a,
  kind FULL
);

WITH productagreement_activity AS (
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity.policyterm_insuranceagreement_id,
    productagreement_activity.policyterm_insuranceagreement_version,
    productagreement_activity.policyterm_insuranceagreement_typename,
    productagreement_activity.policyterm_insuranceagreement_effectiveperiodstart,
    productagreement_activity.policyterm_insuranceagreement_effectiveperiodend,
    productagreement_activity.policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
    productagreement_activity.policyterm_premium_amount,
    productagreement_activity.policyterm_premium_amountcurrency,
    productagreement_activity.policyterm_premium_description,
    productagreement_activity.policyterm_premium_creationdatetime,
    productagreement_activity.policyterm_premiumprovisionspecification_kindofelementname,
    productagreement_activity.policyperiod_insuranceagreement_id,
    productagreement_activity.policyperiod_insuranceagreement_identifier,
    productagreement_activity.policyperiod_insuranceagreement_version,
    productagreement_activity.policyperiod_insuranceagreement_typename,
    productagreement_activity.policyperiod_insuranceagreement_effectiveperiodstart,
    productagreement_activity.policyperiod_insuranceagreement_effectiveperiodend,
    productagreement_activity.policyperiod_insuranceagreement_creationdatetime,
    productagreement_activity.policyperiod_insuranceagreement_renewalindicator, /* make this one as true or false?, */
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.insuranceagreementstatus_name,
    productagreement_activity.insuranceagreementstatus_reason,
    productagreement_activity.insuranceagreementstatus_creationdatetime,
    productagreement_activity.insuranceagreementstatus_effectivedatetime,
    productagreement_activity.insuranceagreementstatus_txmetasourceeventtime,
    productagreement_activity.structuralcomponent_identifier,
    productagreement_activity.structuralcomponent_name,
    productagreement_activity.structuralcomponent_txtypecode,
    productagreement_activity.coverage_txtypecode,
    productagreement_activity.coverage_creationdatetime,
    productagreement_activity.coverage_txmetasourceeventtime,
    productagreement_activity.covprem_premium_id,
    productagreement_activity.covprem_premium_amount,
    productagreement_activity.covprem_premium_amountcurrency,
    productagreement_activity.covprem_premium_description,
    productagreement_activity.covprem_premium_creationdatetime,
    productagreement_activity.covprem_premiumprovisionspecification_name,
    productagreement_activity.covprem_premium_txmetasourceeventtime,
    productagreement_activity.coveragespecification_name,
    productagreement_activity.coveragespecification_productcode,
    productagreement_activity.coveragespecification_txtypecode,
    productagreement_activity.productspecification_kindofelementname,
    productagreement_activity.confproduct_productspecification_name,
    productagreement_activity.confproduct_productspecification_kindofelementname,
    productagreement_activity.confproduct_productspecification_productcode,
    productagreement_activity.confproduct_productspecification_txtypecode,
    productagreement_activity.confproduct_productspecification_marketableperiodstart,
    productagreement_activity.confproduct_productspecification_version,
    productagreement_activity.categorymembership_creationdatetime,
    productagreement_activity.category_name,
    productagreement_activity.seller_partyroleinagreement_partyroleinagreementkind,
    productagreement_activity.seller_party_partykind,
    productagreement_activity.seller_partyname_fullname,
    productagreement_activity.seller_country_name,
    productagreement_activity.organization_party_partykind,
    productagreement_activity.organization_partyname_fullname,
    productagreement_activity.uwcompany_party_partykind,
    productagreement_activity.uwcompany_partyname_fullname,
    productagreement_activity.meta_load_dts /* as product_ts needs to be calculated see jinja calcluate_data_add_by_version */
  FROM w41.sales_affinity.int_productagreement_obt AS productagreement_activity
  WHERE
    productagreement_activity.insuranceagreementstatus_code = 'In Force'
    AND productagreement_activity.insuranceagreement_identifier IN ('W100000004708', 'W100000005423', 'W100000005623')
    AND productagreement_activity.policyperiod_insuranceagreement_effectiveperiodstart < productagreement_activity.policyperiod_insuranceagreement_effectiveperiodend
)
SELECT
  *
FROM productagreement_activity
