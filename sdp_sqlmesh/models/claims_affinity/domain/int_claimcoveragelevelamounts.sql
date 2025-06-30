/* Converted from DBT by Pernilla Irevång, June 9 - GWAFF only */
MODEL (
  name claims_affinity.int_claimcoveragelevelamounts,
  kind FULL,
  start '2023-01-01',
  cron '@daily'
);

WITH txclaimprovisionsummary AS (
  SELECT
    *
  FROM sdp.claim.enr_txclaimprovisionsummary
  WHERE
    txclaimprovisionsummary_txmetasource = 'GWAFF'
    AND txclaimprovisionsummary_txmetachange <> 'Delete'
), txclaimprovisionspecification AS (
  SELECT DISTINCT
    id AS txclaimprovisionspecification_id, /*   txclaimprovisionspecification_id, */ /*    txclaimprovisionspecification_typename */
    typename AS txclaimprovisionspecification_typename
  FROM shared_source_layer.t360_2519.txclaimprovisionspecification
  /* sdp.claim.enr_txclaimprovisionspecification */
  WHERE
    txmetasource = 'TRYG360' AND txmetachange <> 'Delete'
), amounts AS (
  SELECT
    s.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Subrogation'
        AND p.txclaimprovisionspecification_typename = 'Reserve'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS subrogation_reserve,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Subrogation'
        AND p.txclaimprovisionspecification_typename = 'Payment'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS subrogation_payment,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Claim'
        AND p.txclaimprovisionspecification_typename = 'Reserve'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS claim_reserve,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Claim'
        AND p.txclaimprovisionspecification_typename = 'Payment'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS claim_payment,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Expense'
        AND p.txclaimprovisionspecification_typename = 'Reserve'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS expense_reserve,
    SUM(
      CASE
        WHEN s.txclaimprovisionsummary_txtypecode = 'Expense'
        AND p.txclaimprovisionspecification_typename = 'Payment'
        THEN s.txclaimprovisionsummary_txamount
        ELSE 0
      END
    ) AS expense_payment,
    GREATEST(COALESCE(s.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))) AS meta_load_dts /* add p.meta_load_dts when p table is in ehs layer */
  FROM txclaimprovisionsummary AS s
  LEFT JOIN txclaimprovisionspecification AS p
    ON s.txclaimprovisionsummary_txclaimprovisionspecification_basedonid = p.txclaimprovisionspecification_id
  WHERE
    NOT s.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid IS NULL
  GROUP BY
    s.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid,
    GREATEST(COALESCE(s.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))) /* add p.meta_load_dts when p table is in ehs layer */
), final AS (
  SELECT
    txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    expense_payment,
    claim_reserve + claim_payment + expense_reserve + expense_payment - subrogation_reserve - subrogation_payment AS total_amount_balance
  FROM amounts
)
SELECT
  *,
  @generate_invocation_id(claims_affinity.int_claimcoveragelevelamounts) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM final
