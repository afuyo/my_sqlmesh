/* This file is manually added by Pernilla Irevång may 20th-25 */
MODEL (
  name sales_affinity.int_seller,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT DISTINCT
  pria_partyroleinagreement_id AS seller_partyroleinagreement_id,
  pria_partyroleinagreement_insuranceagreement_includingagreementbaseid AS seller_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  pria_partyroleinagreement_party_playingpartyid AS seller_partyroleinagreement_party_playingpartyid,
  pria_party_id AS seller_party_id,
  pria_partyname_id AS seller_partyname_id,
  pria_partyname_fullname AS seller_partyname_fullname,
  pria_partyname_party_ownerid AS seller_partyname_party_ownerid,
  contactmethod_id AS seller_contactmethod_id,
  contactmethod_postaladdress_deliveryaddressid AS seller_contactmethod_postaladdress_deliveryaddressid,
  contactmethod_party_preferringpartyid AS seller_contactmethod_party_preferringpartyid,
  postaladdress_id AS seller_postaladdress_id,
  postaladdress_unstructuredAddress AS seller_postaladdress_unstructuredAddress,
  postaladdress_country_postalcountryid AS seller_postaladdress_country_postalcountryid,
  country_id AS seller_country_id,
  country_name AS seller_country_name,
  pria.meta_load_dts AS meta_load_dts,
  @generate_invocation_id(sales_affinity.int_seller) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyrole_agreement AS pria
LEFT JOIN sdp.sales_affinity.int_contactmethods AS cm
  ON pria.pria_party_id = cm.contactmethod_party_preferringpartyid
WHERE
  pria_partyroleinagreement_partyroleinagreementkind = 'Seller'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
