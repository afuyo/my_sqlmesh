/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_agreement_servicer2,
  kind VIEW
);

SELECT
  partyroleinagreement_id AS uwcompany_partyroleinagreement_id,
  partyroleinagreement_insuranceagreement_includingagreementbaseid AS uwcompany_partyroleinagreement_insuranceagreement_includingagreementbaseid,
  partyroleinagreement_partyroleinagreementkind AS uwcompany_partyroleinagreement_partyroleinagreementkind,
  partyroleinagreement_party_playingpartyid AS uwcompany_partyroleinagreement_party_playingpartyid,
  party_id AS uwcompany_party_id,
  partyname_id AS uwcompany_partyname_id,
  partyname_fullname AS uwcompany_partyname_fullname,
  partyname_party_ownerid AS uwcompany_partyname_party_ownerid,
  base.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_agreement_servicer2) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.sales_affinity.int_partyroleinfo_base AS base
WHERE
  partyroleinagreement_partyroleinagreementkind = 'Agreement Servicer'
