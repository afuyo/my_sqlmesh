MODEL (
  name agreement.int_insuranceagreement_current_versioned_pms,
  kind VIEW
);

SELECT
  versioned.insuranceagreement_identifier AS versioned_insuranceagreement_identifier,
  product_agreement.insuranceagreement_identifier AS productagreement_insuranceagreement_identifier,
  product_agreement.insuranceagreement_version AS productagreement_insuranceagreement_version,
  MAX(VERSIONED.insuranceagreement_version) AS versioned_insuranceagreement_version
FROM iceberg.agreement.enr_insuranceagreement AS versioned
INNER JOIN iceberg.agreement.enr_insuranceagreement AS product_Agreement
  ON (
    product_agreement.insuranceagreement_insuranceagreement_includingagreementid = versioned.insuranceagreement_id
  )
WHERE
  versioned.insuranceagreement_txmetasource = 'PMS'
  AND UPPER(versioned.insuranceagreement_typename) = 'VERSIONED AGREEMENT'
  AND versioned.insuranceagreement_txmetachange <> 'Delete'
  AND product_agreement.insuranceagreement_txmetasource = 'PMS'
  AND UPPER(product_agreement.insuranceagreement_typename) = 'PRODUCT AGREEMENT'
  AND product_agreement.insuranceagreement_txmetachange <> 'Delete'
GROUP BY
  versioned.insuranceagreement_identifier,
  product_agreement.insuranceagreement_identifier,
  product_agreement.insuranceagreement_version
