/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_insured,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT DISTINCT
  pria_partyroleinagreement_id AS insured_partyroleinagreement_id,
  pria_partyroleinagreement_insuranceagreement_includingagreementbaseid AS insured_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  pria_partyroleinagreement_party_playingpartyid AS insured_partyroleinagreement_party_playingpartyid,
  pria_party_id AS insured_party_id,
  pria_partyname_id AS insured_partyname_id,
  pria_partyname_fullname AS insured_partyname_fullname,
  pria_partyname_party_ownerid AS insured_partyname_party_ownerid,
  contactmethod_id AS insured_contactmethod_id,
  contactmethod_postaladdress_deliveryaddressid AS insured_contactmethod_postaladdress_deliveryaddressid,
  contactmethod_party_preferringpartyid AS insured_contactmethod_party_preferringpartyid,
  postaladdress_id AS insured_postaladdress_id,
  postaladdress_unstructuredAddress AS insured_postaladdress_unstructuredAddress,
  postaladdress_country_postalcountryid AS insured_postaladdress_country_postalcountryid,
  country_id AS insured_country_id,
  country_name AS insured_country_name,
  txemailaddress_id AS insured_txemailaddress_id,
  txemailaddress_identifier AS insured_txemailaddress_identifier,
  pria.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_insured) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyrole_agreement AS pria
LEFT JOIN sdp.sales_affinity.int_contactmethods AS cm
  ON pria.pria_party_id = cm.contactmethod_party_preferringpartyid
WHERE
  pria_partyroleinagreement_partyroleinagreementkind = 'Insured'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
