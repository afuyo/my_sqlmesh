/* This file is manually added by Pernilla Irevång may-25 */
MODEL (
  name sales_affinity.int_partyrole_claim,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT DISTINCT
  partyroleinclaim_id AS pric_partyroleinclaim_id,
  partyroleinclaim_claim_involvingclaimbaseid AS pric_partyroleinclaim_claim_involvingclaimbaseid,
  partyroleinclaim_typename AS pric_partyroleinclaim_typename,
  partyroleinclaim_partyroleinclaimkind AS pric_partyroleinclaim_partyroleinclaimkind,
  partyroleinclaim_party_playingpartyid AS pric_partyroleinclaim_party_playingpartyid,
  partyroleinclaim_txmetasource AS pric_partyroleinclaim_txmetasource,
  partyroleinclaim_txmetachange AS pric_partyroleinclaim_txmetachange,
  party_id AS pric_party_id,
  party_partykind AS pric_party_partykind,
  party_txmetachange AS pric_party_txmetachange,
  party_txorganizationidentifier_referencedassignedidentifierid AS pric_party_txorganizationidentifier_referencedassignedidentifierid,
  party_txmetasource AS pric_party_txmetasource,
  partyname_id AS pric_partyname_id,
  partyname_fullname AS pric_partyname_fullname,
  partyname_party_ownerid AS pric_partyname_party_ownerid,
  partyname_txmetasource AS pric_partyname_txmetasource,
  partyname_txmetachange AS pric_partyname_txmetachange,
  CASE
    WHEN p.meta_load_dts >= pric.meta_load_dts
    THEN p.meta_load_dts
    ELSE pric.meta_load_dts
  END AS meta_load_dts,
  @generate_invocation_id(sales_affinity.party.enr_partyroleinclaim) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.party.enr_partyroleinclaim AS pric
LEFT JOIN sdp.sales_affinity.int_pre_party AS p
  ON pric.partyroleinclaim_party_playingpartyid = p.party_id
WHERE
  partyroleinclaim_txmetasource = 'GWAFF'
  AND partyroleinclaim_txmetachange = 'UpsertReplace'
