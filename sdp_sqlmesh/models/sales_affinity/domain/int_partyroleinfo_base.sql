/* This file is manually added by Pernilla Irevång may-25 */
MODEL (
  name sales_affinity.int_partyroleinfo_base,
  kind VIEW
);

SELECT DISTINCT
  partyroleinagreement_id,
  partyroleinagreement_insuranceagreement_includingagreementbaseid,
  partyroleinagreement_partyroleinagreementkind,
  partyroleinagreement_party_playingpartyid,
  partyroleinagreement_txmetasource,
  partyroleinagreement_txmetachange,
  party_id,
  party_partykind,
  party_txmetachange,
  party_txorganizationidentifier_referencedassignedidentifierid, /* ,party_playingpartyid */
  party_txmetasource,
  partyname_id,
  partyname_fullname,
  partyname_party_ownerid,
  partyname_txmetasource,
  partyname_txmetachange,
  contactmethod_id,
  contactmethod_postaladdress_deliveryaddressid,
  contactmethod_TelephoneNumber_TelephoneNumberId,
  contactmethod_TxEmailAddress_EmailAddressId,
  contactmethod_party_preferringpartyid,
  contactmethod_txmetachange,
  pria.meta_load_dts AS meta_load_dts,
  @generate_invocation_id(sales_affinity.party.enr_partyroleinagreement) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.party.enr_partyroleinagreement AS pria
LEFT JOIN sdp.sales_affinity.int_pre_party AS p
  ON pria.partyroleinagreement_party_playingpartyid = p.party_id
LEFT JOIN sdp.party.enr_contactmethod AS cm
  ON p.party_id = cm.contactmethod_party_preferringpartyid
WHERE
  partyroleinagreement_txmetasource = 'GWAFF'
  AND partyroleinagreement_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetachange = 'UpsertReplace'
  AND contactmethod_txmetasource = 'GWAFF'
