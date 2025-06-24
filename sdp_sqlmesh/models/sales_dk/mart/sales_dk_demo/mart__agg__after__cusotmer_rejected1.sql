MODEL (
  name sales_dk.mart__agg_after_customer_rejected1,
  kind FULL,
  start '2024-01-01'
);

WITH cohort AS (
  SELECT
    activity_id,
    ts AS activity_timestamp,
    activity,
    product,
    activity_occurrence,
    JSON_EXTRACT_SCALAR(feature_json, '$.produktbetegnelsetype') AS produktbegnelsetype,
    JSON_EXTRACT_SCALAR(feature_json, '$.insurance_agreement_kind') AS insurance_agreement_kind,
    JSON_EXTRACT_SCALAR(feature_json, '$.tilgangtype') AS tilgangtype,
    ts AS join_ts,
    activity_id AS join_cohort_id,
    product AS join_product,
    activity_repeated_at AS join_cohort_next_ts
  FROM sdp.sales_dk.int_sales_activity2
  WHERE
    1 = 1 AND activity = 'rejected' AND product = '6200019379538'
), aggregate_inforce_before AS (
  SELECT
    join_product,
    join_cohort_id,
    COUNT(cs.ts) AS count_inforce
  FROM cohort AS c
  INNER JOIN sdp.sales_dk.int_sales_activity2 AS cs
    ON c.join_product = cs.product AND cs.ts >= join_ts
  WHERE
    cs.activity = 'renewed' AND cs.product = '6200019379538'
  GROUP BY
    1,
    2
)
SELECT
  *
FROM aggregate_inforce_before
