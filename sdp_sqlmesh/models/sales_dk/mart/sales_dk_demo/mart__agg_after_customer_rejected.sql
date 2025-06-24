MODEL (
  name sales_dk.mart__agg_after_customer_rejected,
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
    1 = 1 AND activity = 'rejected'
), aggregate_inforce_before AS (
  SELECT
    join_product,
    join_cohort_id,
    COUNT(cs.ts) AS count_inforce
  FROM cohort AS c
  INNER JOIN sdp.sales_dk.int_sales_activity2 AS cs
    ON c.join_product = cs.product AND cs.ts >= join_ts
  WHERE
    cs.activity = 'renewed'
  GROUP BY
    1,
    2
), final AS (
  SELECT
    c.activity_timestamp,
    c.product,
    c.activity,
    c.activity_occurrence,
    c.produktbegnelsetype,
    c.tilgangtype,
    c.insurance_agreement_kind,
    c.join_cohort_id,
    fe.count_inforce
  FROM cohort AS c
  LEFT OUTER JOIN aggregate_inforce_before AS fe
    ON c.join_product = fe.join_product AND c.join_cohort_id = fe.join_cohort_id
)
SELECT
  *
FROM final
