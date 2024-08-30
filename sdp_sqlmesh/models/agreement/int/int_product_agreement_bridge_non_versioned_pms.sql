MODEL (
  name agreement.int_product_agreement_bridge_non_versioned_pms,
  kind FULL
);

SELECT
  PRODAGR.insuranceagreement_id,
  PRODAGR.insuranceagreement_identifier,
  PRODAGR.insuranceagreement_version,
  PRODAGR.insuranceagreement_effectiveperiodstart,
  PRODAGR.insuranceagreement_effectiveperiodend,
  PRODAGR.insuranceagreement_insuranceagreement_includingagreementid,
  prodagr.insuranceagreement_typename AS insuranceagreement_typename_parent,
  VERSIONED_AGREEMENT.insuranceagreement_id AS VERSIONED_insuranceagreement_id,
  versioned_agreement.insuranceagreement_insuranceagreement_includingagreementid AS versioned_insuranceagreement_insuranceagreement_includingagreementid,
  VERSIONED_AGREEMENT.insuranceagreement_identifier AS VERSIONED_insuranceagreement_identifier,
  VERSIONED_AGREEMENT.insuranceagreement_version AS VERSIONED_insuranceagreement_version,
  non_versioned.insuranceagreement_id AS non_versioned_insuranceagreement_id,
  non_versioned.insuranceagreement_identifier AS non_versioned_insuranceagreement_identifier,
  non_versioned.insuranceagreement_version AS non_versioned_insuranceagreement_version
FROM iceberg.agreement.enr_insuranceagreement AS PRODAGR
LEFT OUTER JOIN iceberg.agreement.enr_insuranceagreement AS VERSIONED_AGREEMENT
  ON (
    PRODAGR.insuranceagreement_insuranceagreement_includingagreementid = versioned_agreemenT.insuranceagreement_id
  )
INNER JOIN iceberg.agreement.int_insuranceagreement_current_versioned_pms AS CURRENT_POLICY
  ON (
    VERSIONED_AGREEMENT.insuranceagreement_identifier = CURRENT_POLICY.versioned_insuranceagreement_identifier
    AND VERSIONED_AGREEMENT.insuranceagreement_version = CURRENT_POLICY.versioned_insuranceagreement_version
    AND prodagr.insuranceagreement_version = current_policy.productagreement_insuranceagreement_version
    AND prodagr.insuranceagreement_identifier = current_policy.productagreement_insuranceagreement_identifier
  )
LEFT OUTER JOIN iceberg.agreement.enr_insuranceagreement AS non_versioned
  ON (
    versioned_agreement.insuranceagreement_insuranceagreement_includingagreementid = non_versioned.insuranceagreement_id
  )
WHERE
  UPPER(PRODAGR.insuranceagreement_typename) = 'PRODUCT AGREEMENT'
  AND PRODAGR.insuranceagreement_txmetasource = 'PMS'
  AND VERSIONED_AGREEMENT.insuranceagreement_txmetasource = 'PMS'
  AND non_versioned.insuranceagreement_txmetasource = 'PMS'
  AND /* and PRODAGR.insuranceagreement_effectiveperiodend > cast(current_date as varchar) */ PRODAGR.insuranceagreement_txmetachange <> 'Delete'
  AND VERSIONED_AGREEMENT.insuranceagreement_txmetachange <> 'Delete'
  AND non_versioned.insuranceagreement_txmetachange <> 'Delete'
