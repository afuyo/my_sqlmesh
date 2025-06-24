/* This file is manually added by Pernilla Irevång march-25 */
MODEL (
  name sales_affinity.int_party_parentorg,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH tierandparentorg AS (
  SELECT
    CONCAT('GWAFF.PC.organizationid:', id::VARCHAR) AS id,
    tier,
    parentorganization_ext
  FROM sdp.party.ehs_gwaff_pc_organization1
  WHERE
    retired = 0
), joined_organization AS (
  SELECT
    int_pre_party.party_id AS parentorg_party_id,
    int_pre_party.party_partykind AS parentorg_party_partykind,
    int_pre_party.party_txmetachange AS parentorg_party_txmetachange,
    int_pre_party.party_txmetasource AS parentorg_party_txmetasource,
    int_pre_party.partyname_id AS parentorg_partyname_id,
    int_pre_party.partyname_fullname AS parentorg_partyname_fullname,
    int_pre_party.partyname_txmetachange AS parentorg_partyname_txmetachange,
    int_pre_party.partyname_txmetasource AS parentorg_partyname_txmetasource,
    int_pre_party.partyname_party_ownerid AS parentorg_partyname_party_ownerid,
    int_pre_party.meta_load_dts,
    tierandparentorg.tier AS parentorg_tier,
    tierandparentorg.parentorganization_ext AS parentorg_parentorganization_ext
  FROM sdp.sales_affinity.int_pre_party
  LEFT JOIN tierandparentorg
    ON int_pre_party.party_id = tierandparentorg.id
)
SELECT
  *
FROM joined_organization
