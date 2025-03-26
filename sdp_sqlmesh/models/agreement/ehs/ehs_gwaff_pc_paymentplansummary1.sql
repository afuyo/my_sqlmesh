/* This file has been manually created by Pernilla Irevång march 26 2025 */
MODEL (
  name agreement.ehs_gwaff_pc_paymentplansummary1,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key (id),
    batch_size 360
  ),
  tags agreement_raw_ehs,
  start '2022-01-01',
  cron '@daily'
);

WITH dedup AS (
  SELECT
    *
  FROM agreement.ehs_gwaff_pc_paymentplansummary AS dedup_sub
  WHERE
    1 = 1
    AND kafka_OFFSET = (
      SELECT
        MAX(kafka_OFFSET)
      FROM agreement.ehs_gwaff_pc_paymentplansummary AS dedup_at
      WHERE
        1 = 1 AND dedup_sub.id = dedup_at.id
      GROUP BY
        id
    )
), final AS (
  SELECT
    *
  FROM dedup
)
SELECT
  *
FROM final
