MODEL (
  name sales_affinity.int_productagreement_inforce_stream5423a,
  kind FULL
);

WITH productagreement_inforce /* and ( */ /*      productagreement_inforce.insuranceagreement_txmetachange						              = 'UpsertReplace' */ /*    and productagreement_inforce.policyterm_insuranceagreement_txmetachange				      = 'UpsertReplace' */ /*    and productagreement_inforce.policyterm_premium_txmetachange						            = 'UpsertReplace' */ /*    and productagreement_inforce.policyterm_premiumprovisionspecification_txmetachange	= 'UpsertReplace' */ /*    and productagreement_inforce.policyperiod_insuranceagreement_txmetachange			      = 'UpsertReplace' */ /*    and productagreement_inforce.insuranceagreementstatus_txmetachange					        = 'UpsertReplace' */ /*    and productagreement_inforce.structuralcomponent_txmetachange						            = 'UpsertReplace' */ /*    and productagreement_inforce.coverage_txmetachange									                = 'UpsertReplace' */ /*    and productagreement_inforce.covprem_premium_txmetachange							              = 'UpsertReplace' */ /*    and productagreement_inforce.covprem_premiumprovisionspecification_txmetachange		  = 'UpsertReplace' */ /*    and productagreement_inforce.coveragespecification_txmetachange						          = 'UpsertReplace' */ /*    and productagreement_inforce.productspecification_txmetachange						          = 'UpsertReplace' */ /*    and productagreement_inforce.productassociation_txmetachange						            = 'UpsertReplace' */ /*    and productagreement_inforce.confproduct_productassociation_txmetachange			      = 'UpsertReplace' */ /*    and productagreement_inforce.confproduct_productspecification_txmetachange			    = 'UpsertReplace' */ /*    and productagreement_inforce.categorymembership_txmetachange						            = 'UpsertReplace' */ /*    and productagreement_inforce.category_txmetachange									                = 'UpsertReplace' */ /*    and productagreement_inforce.seller_partyroleinagreement_txmetachange				        = 'UpsertReplace' */ /*    and productagreement_inforce.seller_party_txmetachange								              = 'UpsertReplace' */ /*    and productagreement_inforce.seller_partyname_txmetachange							            = 'UpsertReplace' */ /*    and productagreement_inforce.seller_country_txmetachange							              = 'UpsertReplace' */ /*    and productagreement_inforce.organization_partyroleinagreement_txmetachange			    = 'UpsertReplace' */ /*    and productagreement_inforce.organization_party_txmetachange						            = 'UpsertReplace' */ /*    and productagreement_inforce.organization_partyname_txmetachange					          = 'UpsertReplace' */ /*    and productagreement_inforce.uwcompany_partyroleinagreement_txmetachange			      = 'UpsertReplace' */ /*    and productagreement_inforce.uwcompany_party_txmetachange							              = 'UpsertReplace' */ /*    and productagreement_inforce.uwcompany_partyname_txmetachange						            = 'UpsertReplace' */ /*    ) */ AS (
  SELECT
    productagreement_inforce.insuranceagreement_identifier,
    productagreement_inforce.insuranceagreement_typename,
    productagreement_inforce.policyterm_insuranceagreement_version,
    productagreement_inforce.policyterm_insuranceagreement_typename,
    productagreement_inforce.policyterm_insuranceagreement_effectiveperiodstart,
    productagreement_inforce.policyterm_insuranceagreement_effectiveperiodend,
    productagreement_inforce.policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
    productagreement_inforce.policyterm_premium_amount,
    productagreement_inforce.policyterm_premium_amountcurrency,
    productagreement_inforce.policyterm_premium_description,
    productagreement_inforce.policyterm_premium_creationdatetime,
    productagreement_inforce.policyterm_premiumprovisionspecification_kindofelementname,
    productagreement_inforce.policyperiod_insuranceagreement_identifier,
    productagreement_inforce.policyperiod_insuranceagreement_version,
    productagreement_inforce.policyperiod_insuranceagreement_typename,
    productagreement_inforce.policyperiod_insuranceagreement_effectiveperiodstart,
    productagreement_inforce.policyperiod_insuranceagreement_effectiveperiodend,
    productagreement_inforce.policyperiod_insuranceagreement_creationdatetime,
    productagreement_inforce.policyperiod_insuranceagreement_renewalindicator, /* make this one as true or false?, */
    productagreement_inforce.insuranceagreementstatus_code,
    productagreement_inforce.insuranceagreementstatus_name,
    productagreement_inforce.insuranceagreementstatus_reason,
    productagreement_inforce.insuranceagreementstatus_creationdatetime,
    productagreement_inforce.insuranceagreementstatus_effectivedatetime,
    productagreement_inforce.structuralcomponent_identifier,
    productagreement_inforce.structuralcomponent_name,
    productagreement_inforce.structuralcomponent_txtypecode,
    productagreement_inforce.coverage_txtypecode,
    productagreement_inforce.coverage_creationdatetime,
    productagreement_inforce.coverage_txmetasourceeventtime,
    productagreement_inforce.covprem_premium_id,
    productagreement_inforce.covprem_premium_amount,
    productagreement_inforce.covprem_premium_amountcurrency,
    productagreement_inforce.covprem_premium_description,
    productagreement_inforce.covprem_premium_creationdatetime,
    productagreement_inforce.covprem_premiumprovisionspecification_name,
    productagreement_inforce.covprem_premium_txmetasourceeventtime,
    productagreement_inforce.coveragespecification_name,
    productagreement_inforce.coveragespecification_productcode,
    productagreement_inforce.coveragespecification_txtypecode,
    productagreement_inforce.productspecification_kindofelementname,
    productagreement_inforce.confproduct_productspecification_name,
    productagreement_inforce.confproduct_productspecification_kindofelementname,
    productagreement_inforce.confproduct_productspecification_productcode,
    productagreement_inforce.confproduct_productspecification_txtypecode,
    productagreement_inforce.confproduct_productspecification_marketableperiodstart,
    productagreement_inforce.confproduct_productspecification_version,
    productagreement_inforce.categorymembership_creationdatetime,
    productagreement_inforce.category_name,
    productagreement_inforce.seller_partyroleinagreement_partyroleinagreementkind,
    productagreement_inforce.seller_party_partykind,
    productagreement_inforce.seller_partyname_fullname,
    productagreement_inforce.seller_country_name,
    productagreement_inforce.organization_party_partykind,
    productagreement_inforce.organization_partyname_fullname,
    productagreement_inforce.uwcompany_party_partykind,
    productagreement_inforce.uwcompany_partyname_fullname,
    productagreement_inforce.meta_load_dts /* as product_ts needs to be calculated see jinja calcluate_data_add_by_version */
  FROM w41.sales_affinity.int_productagreement_obt AS productagreement_inforce
  WHERE
    productagreement_inforce.insuranceagreementstatus_code = 'In Force'
    AND productagreement_inforce.insuranceagreement_identifier IN ('W100000004708', 'W100000005423')
    AND productagreement_inforce.policyperiod_insuranceagreement_effectiveperiodstart < productagreement_inforce.policyperiod_insuranceagreement_effectiveperiodend
)
SELECT
  *
FROM productagreement_inforce
