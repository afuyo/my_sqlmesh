/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_insured,
  kind VIEW
);

WITH txemailaddress AS (
  SELECT DISTINCT
    txemailaddress_id,
    txemailaddress_identifier,
    txemailaddress_txmetasource
  FROM sdp.party.enr_txemailaddress
  WHERE
    txemailaddress_txmetasource = 'GWAFF'
    AND txemailaddress_txmetachange = 'UpsertReplace'
)
SELECT DISTINCT
  partyroleinagreement_id AS insured_partyroleinagreement_id,
  partyroleinagreement_insuranceagreement_includingagreementbaseid AS insured_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  partyroleinagreement_party_playingpartyid AS insured_partyroleinagreement_party_playingpartyid,
  party_id AS insured_party_id,
  partyname_id AS insured_partyname_id,
  partyname_fullname AS insured_partyname_fullname,
  partyname_party_ownerid AS insured_partyname_party_ownerid,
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
  txemailaddress_txmetasource AS insured_txemailaddress_txmetasource,
  base.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_seller2) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity__372_restructuring_for_clientdata_partyinfo_dependencies.int_partyroleinfo_base AS base
LEFT JOIN sdp.sales_affinity__372_restructuring_for_clientdata_partyinfo_dependencies.int_postaladdress_country
  ON base.contactmethod_postaladdress_deliveryaddressid = int_postaladdress_country.postaladdress_id
LEFT JOIN txemailaddress
  ON base.contactmethod_TxEmailAddress_EmailAddressId = txemailaddress.txemailaddress_id
WHERE
  partyroleinagreement_partyroleinagreementkind = 'Insured'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
