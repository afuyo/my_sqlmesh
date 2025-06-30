/* Converted from DBT by Pernilla Irevång, June 9 */
MODEL (
  name claims_affinity.int_claimcoveragebase_obt,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH enr_claimcoverage AS (
  SELECT
    *
  FROM sdp.claim.enr_claimcoverage
  WHERE
    claimcoverage_txmetasource = 'GWAFF' AND claimcoverage_txmetachange <> 'Delete'
), enr_claim AS (
  SELECT
    *
  FROM sdp.claim.enr_claim
  WHERE
    claim_txmetasource = 'GWAFF' AND claim_txmetachange <> 'Delete'
), enr_claimstatus AS (
  SELECT
    *
  FROM sdp.claim.enr_claimstatus
  WHERE
    claimstatus_txmetasource = 'GWAFF' AND claimstatus_txmetachange <> 'Delete'
), enr_lossoccurrence AS (
  SELECT
    *
  FROM sdp.claim.enr_lossoccurrence
  WHERE
    lossoccurrence_txmetasource = 'GWAFF' AND lossoccurrence_txmetachange <> 'Delete'
), enr_lossnotification AS (
  SELECT
    *
  FROM sdp.claim.enr_lossnotification
  WHERE
    lossnotification_txmetasource = 'GWAFF'
    AND lossnotification_txmetachange <> 'Delete'
), enr_txclaimcoveragespecification AS (
  SELECT
    *
  FROM sdp.claim.enr_txclaimcoveragespecification
)
SELECT
  cc.claimcoverage_claim_includingclaimid,
  cc.claimcoverage_coverage_authorizingagreementcomponentid,
  cc.claimcoverage_txclaimcoveragespecification_basedonid,
  cc.claimcoverage_effectiveperiodend,
  cc.claimcoverage_id,
  cc.claimcoverage_identifier,
  cc.claimcoverage_txtypecode,
  cc.claimcoverage_typename,
  cc.claimcoverage_txMetaSourceEventTime,
  cc.claimcoverage_txMetaSourceKey,
  cc.claimcoverage_txMetaSource,
  c.claim_creationdatetime,
  c.claim_decisionreasondescription,
  c.claim_effectiveperiodend,
  c.claim_effectiveperiodstart,
  c.claim_id,
  c.claim_identifier,
  c.claim_lossoccurrence_initiatinglossoccurrenceid,
  c.claim_txmetasource,
  c.claim_txstplevel,
  c.claim_txtypecode,
  c.claim_typename,
  c.claim_txMetaSourceEventTime,
  c.claim_txMetaSourceKey,
  cs.claimstatus_claim_owningclaimid,
  cs.claimstatus_code,
  cs.claimstatus_id,
  cs.claimstatus_name,
  cs.claimstatus_txtypecode,
  cs.claimstatus_typename,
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
  ts.txclaimcoveragespecification_id,
  ts.txclaimcoveragespecification_txtypecode,
  ts.txclaimcoveragespecification_typename,
  ts.txclaimcoveragespecification_name,
  ts.txclaimcoveragespecification_description,
  ts.txclaimcoveragespecification_txMetaSource,
  ts.txclaimcoveragespecification_txMetaSourceEventTime,
  ts.txclaimcoveragespecification_txMetaSourceKey,
  GREATEST(
    COALESCE(ln.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(lo.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(c.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(cs.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(cc.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(ts.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(claims_affinity.int_claimcoveragebase_obt) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM enr_claimcoverage AS cc
INNER JOIN enr_claim AS c
  ON c.claim_id = cc.claimcoverage_Claim_IncludingClaimId
INNER JOIN enr_claimstatus AS cs
  ON cs.claimstatus_claim_owningclaimid = c.claim_id
INNER JOIN enr_lossoccurrence AS lo
  ON c.claim_lossOccurrence_InitiatingLossOccurrenceId = lo.lossoccurrence_id
INNER JOIN enr_lossnotification AS ln
  ON lo.lossoccurrence_id = ln.lossnotification_lossoccurrence_describedlossoccurrenceid
LEFT JOIN enr_txclaimcoveragespecification AS ts
  ON cc.claimcoverage_txclaimcoveragespecification_basedonid = ts.txclaimcoveragespecification_id
