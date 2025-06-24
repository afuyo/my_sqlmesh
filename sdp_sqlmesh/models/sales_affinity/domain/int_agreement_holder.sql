/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_agreement_holder,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
  pria_partyname_id AS agrholder_partyname_id,
  telephonenumber_id AS agrholder_telephonenumber_id,
  telephonenumber_fullNumber AS agrholder_telephonenumber_fullNumber,
  pria_partyname_fullname AS agrholder_partyname_fullname,
  pria_partyroleinagreement_insuranceagreement_includingagreementbaseid AS agrholder_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  pria.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_agreement_holder) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyrole_agreement AS pria
LEFT JOIN sales_affinity.int_contactmethods AS cm
  ON pria.pria_party_id = cm.contactmethod_party_preferringpartyid
WHERE
  pria_partyroleinagreement_partyroleinagreementkind = 'Agreement Holder'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
