/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_agreement_servicer,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
  pria_partyroleinagreement_id AS uwcompany_partyroleinagreement_id,
  pria_partyroleinagreement_insuranceagreement_includingagreementbaseid AS uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  pria_partyroleinagreement_partyroleinagreementkind AS uwcompany_partyroleinagreement_partyroleinagreementkind,
  pria_partyroleinagreement_party_playingpartyid AS uwcompany_partyroleinagreement_party_playingpartyid,
  pria_party_id AS uwcompany_party_id,
  pria_partyname_id AS uwcompany_partyname_id,
  pria_partyname_fullname AS uwcompany_partyname_fullname,
  pria_partyname_party_ownerid AS uwcompany_partyname_party_ownerid,
  pria.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_agreement_servicer2) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyrole_agreement AS pria
WHERE
  pria_partyroleinagreement_partyroleinagreementkind = 'Agreement Servicer'
