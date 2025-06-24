/* This file is manually added by Pernilla Irevång June 12th-25 */
MODEL (
  name sales_affinity.int_premium_provspec,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
  premium_id AS covprem_premium_id,
  premium_amount AS covprem_premium_amount,
  premium_amountcurrency AS covprem_premium_amountcurrency,
  premium_coverage_providingagreementbaseid AS covprem_premium_coverage_providingagreementbaseid,
  premium_creationdatetime AS covprem_premium_creationdatetime,
  premium_description AS covprem_premium_description,
  premium_insuranceagreement_providingagreementbaseid AS covprem_premium_insuranceagreement_providingagreementbaseid,
  premium_txmetachange AS covprem_premium_txmetachange,
  premium_txmetasource AS covprem_premium_txmetasource,
  premium_txmetasourceeventtime AS covprem_premium_txmetasourceeventtime,
  premium_txmetasourcekey AS covprem_premium_txmetasourcekey,
  premium_premiumprovisionspecification_isbasedonspecificationid AS covprem_premium_premiumprovisionspecification_isbasedonspecificationid,
  premiumprovisionspecification_id AS covprem_premiumprovisionspecification_id,
  premiumprovisionspecification_txmetachange AS covprem_premiumprovisionspecification_txmetachange,
  premiumprovisionspecification_name AS covprem_premiumprovisionspecification_name,
  premiumprovisionspecification_kindofelementname AS covprem_premiumprovisionspecification_kindofelementname,
  p.meta_load_dts,
  @generate_invocation_id(sales_affinity.int_premium_provspec) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.finance.enr_premium AS p
LEFT JOIN sdp.finance.enr_premiumprovisionspecification AS ps
  ON p.premium_premiumprovisionspecification_isbasedonspecificationid = ps.premiumprovisionspecification_id
WHERE
  p.premium_txmetasource = 'GWAFF'
  AND p.premium_txmetachange = 'UpsertReplace'
  AND ps.premiumprovisionspecification_txmetachange = 'UpsertReplace'
