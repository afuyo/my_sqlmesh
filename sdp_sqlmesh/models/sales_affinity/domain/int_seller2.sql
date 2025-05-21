/* This file is manually added by Pernilla Irevång may 20th-25 */
MODEL (
  name sales_affinity.int_seller2,
  kind VIEW
);

SELECT
  partyroleinagreement_id AS seller_partyroleinagreement_id,
  partyroleinagreement_insuranceagreement_includingagreementbaseid AS seller_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  partyroleinagreement_party_playingpartyid AS seller_partyroleinagreement_party_playingpartyid,
  party_id AS seller_party_id,
  partyname_id AS seller_partyname_id,
  partyname_fullname AS seller_partyname_fullname,
  partyname_party_ownerid AS seller_partyname_party_ownerid,
  contactmethod_id AS seller_contactmethod_id,
  contactmethod_postaladdress_deliveryaddressid AS seller_contactmethod_postaladdress_deliveryaddressid,
  contactmethod_party_preferringpartyid AS seller_contactmethod_party_preferringpartyid,
  postaladdress_id AS seller_postaladdress_id,
  postaladdress_unstructuredAddress AS seller_postaladdress_unstructuredAddress,
  postaladdress_country_postalcountryid AS seller_postaladdress_country_postalcountryid,
  country_id AS seller_country_id,
  country_name AS seller_country_name,
  int_partyroleinfo_base.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_seller2) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyroleinfo_base
LEFT JOIN sdp.sales_affinity.int_postaladdress_country
  ON int_partyroleinfo_base.contactmethod_postaladdress_deliveryaddressid = int_postaladdress_country.postaladdress_id
WHERE
  partyroleinagreement_partyroleinagreementkind = 'Seller'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
