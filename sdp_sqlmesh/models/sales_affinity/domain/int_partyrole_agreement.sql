/* This file is manually added by Pernilla Irevång june-25 */
MODEL (
  name sales_affinity.int_partyrole_agreement,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT DISTINCT
  partyroleinagreement_id AS pria_partyroleinagreement_id,
  partyroleinagreement_insuranceagreement_includingagreementbaseid AS pria_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  partyroleinagreement_partyroleinagreementkind AS pria_partyroleinagreement_partyroleinagreementkind,
  partyroleinagreement_party_playingpartyid AS pria_partyroleinagreement_party_playingpartyid,
  partyroleinagreement_txmetasource AS pria_partyroleinagreement_txmetasource,
  partyroleinagreement_txmetachange AS pria_partyroleinagreement_txmetachange,
  party_id AS pria_party_id,
  party_partykind AS pria_party_partykind,
  party_txmetachange AS pria_party_txmetachange,
  party_txorganizationidentifier_referencedassignedidentifierid AS pria_party_txorganizationidentifier_referencedassignedidentifierid,
  party_txmetasource AS pria_party_txmetasource,
  partyname_id AS pria_partyname_id,
  partyname_fullname AS pria_partyname_fullname,
  partyname_party_ownerid AS pria_partyname_party_ownerid,
  partyname_txmetasource AS pria_partyname_txmetasource,
  partyname_txmetachange AS pria_partyname_txmetachange,
  CASE
    WHEN p.meta_load_dts >= pria.meta_load_dts
    THEN p.meta_load_dts
    ELSE pria.meta_load_dts
  END AS meta_load_dts,
  @generate_invocation_id(sales_affinity.party.enr_partyroleinagreement) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.party.enr_partyroleinagreement AS pria
LEFT JOIN sdp.sales_affinity.int_pre_party AS p
  ON pria.partyroleinagreement_party_playingpartyid = p.party_id
WHERE
  partyroleinagreement_txmetasource = 'GWAFF'
  AND partyroleinagreement_txmetachange = 'UpsertReplace'
