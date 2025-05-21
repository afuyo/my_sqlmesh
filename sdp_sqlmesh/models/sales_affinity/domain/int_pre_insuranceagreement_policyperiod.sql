/* This file is manually added by Pernilla Irevång march-25 */
MODEL (
  name sales_affinity.int_pre_insuranceagreement_policyperiod,
  kind VIEW
);

/* sales_date, paymenttype and clientpremium */
WITH sales_date AS (
  SELECT
    CONCAT('GWAFF.id:', ehs_gwaff_pc_policyperiod1.id::VARCHAR) AS id,
    FROM_UNIXTIME(ehs_gwaff_pc_policyperiod1.writtendate / 1000000)::TIMESTAMP(6) AS writtendate,
    ehs_gwaff_pc_paymentplansummary1.name,
    ehs_gwaff_pc_policyperiod1.TotalCostRPT::VARCHAR
  FROM sdp.agreement.ehs_gwaff_pc_policyperiod1
  LEFT JOIN sdp.agreement.ehs_gwaff_pc_paymentplansummary1
    ON ehs_gwaff_pc_policyperiod1.id = ehs_gwaff_pc_paymentplansummary1.policyperiod
  WHERE
    ehs_gwaff_pc_policyperiod1.status = 10
    AND ehs_gwaff_pc_paymentplansummary1.retired = 0
    AND ehs_gwaff_pc_policyperiod1.retired = 0
), clientpremium AS (
  SELECT
    financialprovision_id,
    financialprovision_amount,
    financialprovision_amountcurrency,
    financialprovision_description,
    financialprovision_txidentifier,
    financialprovision_txmetaloadtime,
    financialprovision_txmetasource,
    financialprovision_txmetasourceeventtime,
    financialprovision_txmetasourceeventtimelocal,
    financialprovision_txmetasourcekey,
    financialprovision_financialprovisionspecification_isbasedonspecificationid,
    financialprovision_insuranceagreement_providingagreementbaseid,
    financialprovisionspecification_id,
    financialprovisionspecification_description,
    financialprovisionspecification_internalname,
    financialprovisionspecification_name,
    financialprovisionspecification_txmetasourcekey
  FROM sdp.sales_affinity.int_clientpremium
), joined_period AS (
  SELECT
    int_insuranceagreement.insuranceagreement_id,
    sales_date.name AS insuranceagreement_paymenttype,
    sales_date.writtendate AS insuranceagreement_salesdate,
    sales_date.TotalCostRPT AS insuranceagreement_clientpremium,
    int_insuranceagreement.insuranceagreement_creationdatetime,
    int_insuranceagreement.insuranceagreement_effectiveperiodend,
    int_insuranceagreement.insuranceagreement_effectiveperiodstart,
    int_insuranceagreement.insuranceagreement_identifier,
    int_insuranceagreement.insuranceagreement_renewalindicator,
    int_insuranceagreement.insuranceagreement_txmetachange,
    int_insuranceagreement.insuranceagreement_txmetaloadtime,
    int_insuranceagreement.insuranceagreement_txmetasource,
    int_insuranceagreement.insuranceagreement_txmetasourceeventtime,
    int_insuranceagreement.insuranceagreement_txmetasourcekey,
    int_insuranceagreement.insuranceagreement_typename,
    int_insuranceagreement.insuranceagreement_version,
    int_insuranceagreement.insuranceagreement_financialprovision_providedfinancialprovisionid,
    int_insuranceagreement.insuranceagreement_insuranceagreement_includingagreementid,
    int_insuranceagreement.insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
    clientpremium.financialprovision_id,
    clientpremium.financialprovision_amount,
    clientpremium.financialprovision_amountcurrency,
    clientpremium.financialprovision_description,
    clientpremium.financialprovision_txidentifier,
    clientpremium.financialprovision_txmetaloadtime,
    clientpremium.financialprovision_txmetasource,
    clientpremium.financialprovision_txmetasourceeventtime,
    clientpremium.financialprovision_txmetasourceeventtimelocal,
    clientpremium.financialprovision_txmetasourcekey,
    clientpremium.financialprovision_financialprovisionspecification_isbasedonspecificationid,
    clientpremium.financialprovision_insuranceagreement_providingagreementbaseid,
    clientpremium.financialprovisionspecification_id,
    clientpremium.financialprovisionspecification_description,
    clientpremium.financialprovisionspecification_internalname,
    clientpremium.financialprovisionspecification_name,
    clientpremium.financialprovisionspecification_txmetasourcekey,
    int_insuranceagreement.meta_load_dts
  FROM sdp.sales_affinity.int_insuranceagreement
  LEFT JOIN sales_date
    ON int_insuranceagreement.insuranceagreement_id = sales_date.id
  LEFT JOIN clientpremium
    ON int_insuranceagreement.insuranceagreement_id = clientpremium.financialprovision_insuranceagreement_providingagreementbaseid
  WHERE
    int_insuranceagreement.insuranceagreement_typename = 'Policy Period Agreement'
)
SELECT
  *
FROM joined_period
