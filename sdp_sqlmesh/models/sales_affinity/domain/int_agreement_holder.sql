/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_agreement_holder,
  kind VIEW
);

WITH telephone AS (
  SELECT
    *
  FROM sdp.party.enr_telephonenumber
  WHERE
    telephonenumber_txmetachange = 'UpsertReplace'
    AND telephonenumber_txmetasource = 'GWAFF'
)
SELECT
  partyname_id AS agrholder_partyname_id,
  telephonenumber_id AS agrholder_telephonenumber_id,
  telephonenumber_fullNumber AS agrholder_telephonenumber_fullNumber,
  partyname_fullname AS agrholder_partyname_fullname,
  partyroleinagreement_insuranceagreement_includingagreementbaseid AS agrholder_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  base.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_agreement_holder) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyroleinfo_base AS base
LEFT JOIN telephone AS t
  ON base.contactmethod_TelephoneNumber_TelephoneNumberId = t.telephonenumber_id
WHERE
  partyroleinagreement_partyroleinagreementkind = 'Agreement Holder'
