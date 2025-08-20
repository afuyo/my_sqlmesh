MODEL (
  name commission.int_insuranceagreement_versioned_pms,
  kind FULL
);

WITH customer_pms AS (
  SELECT
    partyname.partyname_id,
    partyname.partyname_fullname,
    partyname.partyname_partynamekind,
    partyroleinagreement.partyroleinagreement_insuranceagreement_includingagreementbaseid
  FROM party.enr_partyname AS partyname
  JOIN party.enr_partyroleinagreement AS partyroleinagreement
    ON partyroleinagreement.partyroleinagreement_party_playingpartyid = partyname.partyname_id
  WHERE
    partyroleinagreement.partyroleinagreement_txmetasource = 'PMS'
    AND partyroleinagreement.partyroleinagreement_partyroleinagreementkind = 'Agreement Holder'
)
SELECT
  versioned.insuranceagreement_id AS versioned_insuranceagreement_id,
  versioned.insuranceagreement_name AS versioned_insuranceagreement_name,
  versioned.insuranceagreement_identifier AS versioned_insuranceagreement_identifier,
  versioned.insuranceagreement_version AS versioned_insuranceagreement_version,
  versioned.insuranceagreement_effectiveperiodstart AS versioned_insuranceagreement_effectiveperiodstart,
  versioned.insuranceagreement_effectiveperiodend AS versioned_insuranceagreement_effectiveperiodend,
  product_agreement.insuranceagreement_id AS productagreement_insuranceagreement_id,
  product_agreement.insuranceagreement_identifier AS productagreement_insuranceagreement_identifier,
  product_agreement.insuranceagreement_version AS productagreement_insuranceagreement_version,
  product_agreement.insuranceagreement_effectiveperiodstart AS productagreement_insuranceagreement_effectiveperiodstart,
  product_agreement.insuranceagreement_effectiveperiodend AS productagreement_insuranceagreement_effectiveperiodend,
  product_agreement.insuranceagreement_insuranceagreement_includingagreementid AS productagreement_insuranceagreement_insuranceagreement_includingagreementid,
  customer_pms.partyname_partynamekind,
  customer_pms.partyname_id
FROM agreement.enr_insuranceagreement AS versioned
INNER JOIN agreement.enr_insuranceagreement AS product_Agreement
  ON (
    product_agreement.insuranceagreement_insuranceagreement_includingagreementid = versioned.insuranceagreement_id
  )
LEFT JOIN customer_pms
  ON customer_pms.partyroleinagreement_insuranceagreement_includingagreementbaseid = versioned.insuranceagreement_id
WHERE
  versioned.insuranceagreement_txmetasource = 'PMS'
  AND UPPER(versioned.insuranceagreement_typename) = 'VERSIONED AGREEMENT'
  AND versioned.insuranceagreement_txmetachange <> 'Delete'
  AND product_agreement.insuranceagreement_txmetasource = 'PMS'
  AND UPPER(product_agreement.insuranceagreement_typename) = 'PRODUCT AGREEMENT'
  AND product_agreement.insuranceagreement_txmetachange <> 'Delete'
