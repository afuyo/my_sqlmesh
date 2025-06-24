/* This file is manually added by Pernilla Irevång may-25 */
MODEL (
  name sales_affinity.int_insuranceagreement_full,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

/* This model contains Guidewire affinity hierarchical insuranceagreement, policyterm and policy period. As well as insruanceagrementstatus,
 writtendate=salesdate, name=paymenttype and TotalCostRPT=clientpremium from raw topic policyperiod. */
WITH sales_date AS (
  SELECT
    CONCAT('GWAFF.id:', ehs_gwaff_pc_policyperiod1.id::VARCHAR) AS id,
    FROM_UNIXTIME(ehs_gwaff_pc_policyperiod1.writtendate / 1000000)::VARCHAR::TIMESTAMP(3)::VARCHAR AS policyperiod_insuranceagreement_salesdate,
    ehs_gwaff_pc_paymentplansummary1.name AS policyperiod_insuranceagreement_paymenttype,
    ehs_gwaff_pc_policyperiod1.TotalCostRPT::VARCHAR AS policyperiod_insuranceagreement_clientpremium
  FROM sdp.agreement.ehs_gwaff_pc_policyperiod1
  LEFT JOIN sdp.agreement.ehs_gwaff_pc_paymentplansummary1
    ON ehs_gwaff_pc_policyperiod1.id = ehs_gwaff_pc_paymentplansummary1.policyperiod
  WHERE
    ehs_gwaff_pc_policyperiod1.status = 10
    AND ehs_gwaff_pc_paymentplansummary1.retired = 0
    AND ehs_gwaff_pc_policyperiod1.retired = 0
), noversionedagre AS (
  SELECT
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
    insuranceagreement_txagreementidentifier_referencedassignedidentifierid
  FROM sdp.agreement.enr_insuranceagreement
  WHERE
    insuranceagreement_typename = 'Non-versioned Agreement'
    AND insuranceagreement_txmetasource = 'GWAFF'
    AND insuranceagreement_txmetachange = 'UpsertReplace'
), policyterm AS (
  SELECT
    insuranceagreement_id AS policyterm_insuranceagreement_id,
    insuranceagreement_effectiveperiodend AS policyterm_insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart AS policyterm_insuranceagreement_effectiveperiodstart,
    insuranceagreement_identifier AS policyterm_insuranceagreement_identifier,
    insuranceagreement_txmetachange AS policyterm_insuranceagreement_txmetachange,
    insuranceagreement_typename AS policyterm_insuranceagreement_typename,
    insuranceagreement_version AS policyterm_insuranceagreement_version,
    insuranceagreement_insuranceagreement_includingagreementid AS policyterm_insuranceagreement_insuranceagreement_includingagreementid,
    insuranceagreement_txagreementidentifier_referencedassignedidentifierid AS policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid
  FROM sdp.agreement.enr_insuranceagreement
  WHERE
    insuranceagreement_typename = 'Policy Term Agreement'
    AND insuranceagreement_txmetasource = 'GWAFF'
    AND insuranceagreement_txmetachange = 'UpsertReplace'
), policyperiod AS (
  SELECT
    insuranceagreement_id AS policyperiod_insuranceagreement_id,
    insuranceagreement_creationdatetime AS policyperiod_insuranceagreement_creationdatetime,
    insuranceagreement_effectiveperiodend AS policyperiod_insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart AS policyperiod_insuranceagreement_effectiveperiodstart,
    insuranceagreement_identifier AS policyperiod_insuranceagreement_identifier,
    insuranceagreement_renewalindicator AS policyperiod_insuranceagreement_renewalindicator,
    insuranceagreement_txmetachange AS policyperiod_insuranceagreement_txmetachange,
    insuranceagreement_txmetasourceeventtime AS policyperiod_insuranceagreement_txmetasourceeventtime,
    insuranceagreement_typename AS policyperiod_insuranceagreement_typename,
    insuranceagreement_version AS policyperiod_insuranceagreement_version,
    insuranceagreement_insuranceagreement_includingagreementid AS policyperiod_insuranceagreement_insuranceagreement_includingagreementid,
    insuranceagreementstatus_id,
    insuranceagreementstatus_code,
    insuranceagreementstatus_creationdatetime,
    insuranceagreementstatus_effectivedatetime,
    insuranceagreementstatus_name,
    insuranceagreementstatus_reason,
    insuranceagreementstatus_txmetachange,
    insuranceagreementstatus_txmetasourceeventtime,
    insuranceagreementstatus_insuranceagreement_owningagreementbaseid,
    enr_insuranceagreement.meta_load_dts
  FROM sdp.agreement.enr_insuranceagreement
  LEFT JOIN sdp.agreement.enr_insuranceagreementstatus
    ON enr_insuranceagreement.insuranceagreement_id = enr_insuranceagreementstatus.insuranceagreementstatus_insuranceagreement_owningagreementbaseid
  WHERE
    insuranceagreement_typename = 'Policy Period Agreement'
    AND insuranceagreement_txmetasource = 'GWAFF'
    AND insuranceagreement_txmetachange = 'UpsertReplace'
    AND insuranceagreementstatus_txmetasource = 'GWAFF'
    AND insuranceagreementstatus_txmetachange = 'UpsertReplace'
), joined_period AS (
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
    policyperiod.policyperiod_insuranceagreement_id,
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
    policyperiod.meta_load_dts,
    @generate_invocation_id(sales_affinity.int_insuranceagreement_full) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM noversionedagre
  LEFT JOIN policyterm
    ON noversionedagre.insuranceagreement_id = policyterm.policyterm_insuranceagreement_insuranceagreement_includingagreementid
  LEFT JOIN policyperiod
    ON policyterm.policyterm_insuranceagreement_id = policyperiod.policyperiod_insuranceagreement_insuranceagreement_includingagreementid
  LEFT JOIN sales_date
    ON policyperiod.policyperiod_insuranceagreement_id = sales_date.id
)
SELECT
  *
FROM joined_period
