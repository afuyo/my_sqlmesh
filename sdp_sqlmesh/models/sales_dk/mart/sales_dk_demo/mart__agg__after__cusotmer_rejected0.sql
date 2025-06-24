MODEL (
  name sales_dk.mart__agg_after_customer_rejected0,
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
)
SELECT
  *
FROM cohort
