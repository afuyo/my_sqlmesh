/* Converted from DBT by Pernilla Irevång, June 9 */
MODEL (
  name claims_affinity.int_claimbase,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
  c.claim_id,
  c.claim_identifier,
  c.claim_effectivePeriodStart,
  c.claim_effectivePeriodEnd,
  c.claim_creationDateTime,
  c.claim_txMetaSourceEventTime,
  c.claim_txMetaSourceKey,
  c.claim_LossOccurrence_InitiatingLossOccurrenceId,
  cs.claimstatus_id,
  cs.claimstatus_Claim_OwningClaimId,
  cs.claimstatus_code,
  cs.claimstatus_name,
  cs.claimstatus_typeName,
  cs.claimstatus_txTypeCode,
  cs.claimstatus_creationDateTime,
  cs.claimstatus_txMetaSourceEventTime,
  cs.claimstatus_txMetaSourceKey,
  lo.lossoccurrence_id,
  lo.lossoccurrence_description,
  lo.lossoccurrence_dateTime,
  lo.lossoccurrence_creationDateTime,
  lo.lossoccurrence_txMetaSourceEventTime,
  lo.lossoccurrence_txMetaSourceKey,
  ln.lossnotification_id,
  ln.lossnotification_LossOccurrence_DescribedLossOccurrenceId,
  ln.lossnotification_receptionDateTime,
  ln.lossnotification_declarationDateTime,
  ln.lossnotification_creationDateTime,
  ln.lossnotification_method,
  ln.lossnotification_txMetaSourceEventTime,
  ln.lossnotification_txMetaSourceKey,
  GREATEST(
    COALESCE(ln.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(lo.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(c.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(cs.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(claims_affinity.int_claimbase) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.claim.enr_claim AS c
INNER JOIN sdp.claim.enr_claimstatus AS cs
  ON cs.claimstatus_claim_owningclaimid = c.claim_id
INNER JOIN sdp.claim.enr_lossoccurrence AS lo
  ON c.claim_lossOccurrence_InitiatingLossOccurrenceId = lo.lossoccurrence_id
INNER JOIN sdp.claim.enr_lossnotification AS ln
  ON lo.lossoccurrence_id = ln.lossnotification_lossoccurrence_describedlossoccurrenceid
WHERE
  ln.lossnotification_txmetasource = 'GWAFF'
  AND lo.lossoccurrence_txmetasource = 'GWAFF'
  AND c.claim_txmetasource = 'GWAFF'
  AND cs.claimstatus_txmetasource = 'GWAFF'
  AND ln.lossnotification_txmetachange <> 'Delete'
  AND lo.lossoccurrence_txmetachange <> 'Delete'
  AND c.claim_txmetachange <> 'Delete'
  AND cs.claimstatus_txmetachange <> 'Delete'
