/* This file is manually added by Pernilla Irevång June 13th-25 */
MODEL (
  name sales_affinity.int_productagreement,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH strcomp AS (
  SELECT
    structuralcomponent_id,
    structuralcomponent_identifier,
    structuralcomponent_insuranceagreement_includingagreementbaseid,
    structuralcomponent_name,
    structuralcomponent_txmetasource,
    structuralcomponent_txmetasourcekey,
    structuralcomponent_txmetachange,
    structuralcomponent_txtypecode,
    meta_load_dts
  FROM sdp.agreement.enr_structuralcomponent
  WHERE
    structuralcomponent_txmetasource = 'GWAFF'
    AND structuralcomponent_txmetachange = 'UpsertReplace'
), cov AS (
  SELECT
    coverage_id,
    coverage_identifier,
    coverage_creationdatetime,
    coverage_txtypecode,
    coverage_txmetasourceeventtime,
    coverage_coveragespecification_isbasedonspecificationid,
    coverage_structuralcomponent_includingagreementbaseid,
    coverage_txmetachange,
    coverage_txmetasource,
    meta_load_dts
  FROM sdp.agreement.enr_coverage
  WHERE
    coverage_txmetasource = 'GWAFF' AND coverage_txmetachange = 'UpsertReplace'
)
SELECT DISTINCT
  insuranceagreement_id,
  insuranceagreement_creationdatetime,
  insuranceagreement_effectiveperiodend,
  insuranceagreement_effectiveperiodstart,
  insuranceagreement_identifier,
  insuranceagreement_txmetachange,
  insuranceagreement_txmetasource,
  insuranceagreement_txmetasourceeventtime,
  insuranceagreement_txmetasourcekey,
  insuranceagreement_typename,
  insuranceagreement_version,
  insuranceagreement_insuranceagreement_includingagreementid,
  insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
  policyterm_insuranceagreement_id,
  policyterm_insuranceagreement_effectiveperiodend,
  policyterm_insuranceagreement_effectiveperiodstart,
  policyterm_insuranceagreement_identifier,
  policyterm_insuranceagreement_txmetachange,
  policyterm_insuranceagreement_typename,
  policyterm_insuranceagreement_version,
  policyterm_insuranceagreement_insuranceagreement_includingagreementid,
  policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
  policyperiod_insuranceagreement_id,
  policyperiod_insuranceagreement_creationdatetime,
  policyperiod_insuranceagreement_effectiveperiodend,
  policyperiod_insuranceagreement_effectiveperiodstart,
  policyperiod_insuranceagreement_identifier,
  policyperiod_insuranceagreement_renewalindicator,
  policyperiod_insuranceagreement_txmetachange,
  policyperiod_insuranceagreement_txmetasourceeventtime,
  policyperiod_insuranceagreement_typename,
  policyperiod_insuranceagreement_version,
  policyperiod_insuranceagreement_insuranceagreement_includingagreementid,
  policyperiod_insuranceagreement_paymenttype,
  policyperiod_insuranceagreement_salesdate,
  policyperiod_insuranceagreement_clientpremium,
  insuranceagreementstatus_id,
  insuranceagreementstatus_code,
  insuranceagreementstatus_creationdatetime,
  insuranceagreementstatus_effectivedatetime,
  insuranceagreementstatus_name,
  insuranceagreementstatus_reason,
  insuranceagreementstatus_txmetachange,
  insuranceagreementstatus_txmetasourceeventtime,
  insuranceagreementstatus_insuranceagreement_owningagreementbaseid,
  structuralcomponent_id,
  structuralcomponent_identifier,
  structuralcomponent_name,
  structuralcomponent_txmetachange,
  structuralcomponent_txmetasource,
  structuralcomponent_txmetasourcekey,
  structuralcomponent_txtypecode,
  structuralcomponent_insuranceagreement_includingagreementbaseid,
  coverage_id,
  coverage_creationdatetime,
  coverage_identifier,
  coverage_txmetachange,
  coverage_txmetasource,
  coverage_txmetasourceeventtime,
  coverage_txtypecode,
  coverage_coveragespecification_isbasedonspecificationid,
  coverage_structuralcomponent_includingagreementbaseid,
  covprem_premium_id,
  covprem_premium_amount,
  covprem_premium_amountcurrency,
  covprem_premium_creationdatetime,
  covprem_premium_description,
  covprem_premium_txmetachange,
  covprem_premium_txmetasource,
  covprem_premium_txmetasourceeventtime,
  covprem_premium_txmetasourcekey,
  covprem_premium_coverage_providingagreementbaseid,
  covprem_premiumprovisionspecification_name,
  covprem_premiumprovisionspecification_txmetachange,
  GREATEST(
    COALESCE(ia.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(strcomp.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(cov.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(pps.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(sales_affinity.int_productagreement9) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_insuranceagreement_full AS ia
LEFT JOIN strcomp
  ON ia.policyperiod_insuranceagreement_id = strcomp.structuralcomponent_insuranceagreement_includingagreementbaseid
LEFT JOIN cov
  ON strcomp.structuralcomponent_id = cov.coverage_structuralcomponent_includingagreementbaseid
LEFT JOIN sdp.sales_affinity.int_premium_provspec AS pps
  ON cov.coverage_id = pps.covprem_premium_coverage_providingagreementbaseid
