/* This file is manually added by Pernilla Irevång may 20th-25 */
MODEL (
  name sales_affinity.rpt_clientdata_partners_gwaff,
  kind VIEW
);

WITH org AS (
  SELECT
    organization_partyname_fullname AS organization,
    organization_parentorg_partyname_fullname AS parentorg,
    organization_parentorg_parentorganization_ext AS parentorganization_ext,
    organization_partyroleinagreement_insuranceagreement_includingagreementbaseid
  FROM sdp.sales_affinity.int_agreement_producer
), txemailPolicynum AS (
  SELECT
    insured_txemailaddress_id,
    CASE
      WHEN insured_txemailaddress_identifier IS NULL
      THEN 'No email'
      ELSE insured_txemailaddress_identifier
    END AS emailaddress,
    ia.insuranceagreement_identifier
  FROM sdp.sales_affinity.int_insuranceagreement_full AS ia
  INNER JOIN sdp.sales_affinity.int_insured AS insured
    ON ia.policyperiod_insuranceagreement_id = insured.insured_partyroleinagreement_insuranceagreement_includingagreementbaseid
), agreementinsured AS (
  SELECT
    insured_partyname_id AS id,
    DATE(SUBSTRING(ia.policyperiod_insuranceagreement_salesdate, 1, 10))::VARCHAR AS salesdate,
    insuranceagreement_identifier AS policynumber,
    insured_partyname_fullname AS fullname,
    CASE
      WHEN insured_postaladdress_unstructuredAddress IS NULL
      THEN 'No Address'
      ELSE insured_postaladdress_unstructuredAddress
    END AS postaladdress,
    CASE
      WHEN insured_country_name IS NULL
      THEN 'No Country'
      ELSE insured_country_name
    END AS country,
    insured_partyroleinagreement_insuranceagreement_includingagreementbaseid
  FROM sdp.sales_affinity.int_insuranceagreement_full AS ia
  INNER JOIN sdp.sales_affinity.int_insured AS insured
    ON ia.policyperiod_insuranceagreement_id = insured.insured_partyroleinagreement_insuranceagreement_includingagreementbaseid
), agreementagrholder AS (
  SELECT
    insuranceagreement_identifier,
    CASE
      WHEN agrholder_telephonenumber_fullNumber IS NULL
      THEN 'No Telephonenumber'
      ELSE agrholder_telephonenumber_fullNumber
    END AS telephonenumber
  FROM sdp.sales_affinity.int_insuranceagreement_full AS ia
  INNER JOIN sdp.sales_affinity.int_agreement_holder AS agrhold
    ON ia.policyperiod_insuranceagreement_id = agrhold.agrholder_partyroleinagreement_insuranceagreement_includingagreementbaseid
)
SELECT DISTINCT
  CONCAT(fullname, '|', organization) AS id,
  salesdate,
  policynumber,
  fullname,
  emailaddress,
  telephonenumber,
  postaladdress,
  country,
  organization,
  parentorg,
  parentorganization_ext
FROM agreementinsured
LEFT JOIN agreementagrholder
  ON agreementinsured.policynumber = agreementagrholder.insuranceagreement_identifier
LEFT JOIN org
  ON agreementinsured.insured_partyroleinagreement_InsuranceAgreement_IncludingAgreementBaseId = org.organization_partyroleinagreement_insuranceagreement_includingagreementbaseid
LEFT JOIN txemailPolicynum
  ON agreementinsured.policynumber = txemailPolicynum.insuranceagreement_identifier
WHERE
  country <> 'No Country' AND emailaddress <> 'No email'
