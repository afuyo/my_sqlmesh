/* Converted from DBT by Pernilla Irevång, June 9 - GWAFF only */
MODEL (
  name claims_affinity.int_claimrole_serviceparticipant,
  kind FULL,
  start '2023-01-01',
  cron '@daily'
);

WITH enr_claim AS (
  SELECT
    *
  FROM sdp.claim.enr_claim
  WHERE
    claim_txmetasource = 'GWAFF' AND claim_txmetachange <> 'Delete'
), int_partyrole_claim AS (
  SELECT
    *
  FROM sdp.sales_affinity.int_partyrole_claim
  WHERE
    pric_partyroleinclaim_typename = 'Service Participant'
), final AS (
  SELECT
    enr_claim.claim_id,
    enr_claim.claim_identifier,
    int_partyrole_claim.pric_party_id,
    int_partyrole_claim.pric_partyroleinclaim_partyroleinclaimkind,
    int_partyrole_claim.pric_partyroleinclaim_typename,
    int_partyrole_claim.pric_party_partykind,
    int_partyrole_claim.pric_partyname_fullname,
    GREATEST(
      COALESCE(enr_claim.meta_load_dts, '1900-01-01'::TIMESTAMP(6)),
      COALESCE(int_partyrole_claim.meta_load_dts, '1900-01-01'::TIMESTAMP(6))
    ) AS meta_load_dts,
    @generate_invocation_id(claims_affinity.int_claimrole_serviceparticipant) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM enr_claim
  INNER JOIN int_partyrole_claim
    ON enr_claim.claim_id = int_partyrole_claim.pric_partyroleinclaim_claim_involvingclaimbaseid
)
SELECT
  *
FROM final
