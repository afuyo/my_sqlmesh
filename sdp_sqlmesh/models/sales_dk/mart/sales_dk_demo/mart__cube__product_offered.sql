MODEL (
  name sales_dk.mart__cube__product_offered,
  kind FULL,
  start '2024-01-01'
);

WITH cte_prep AS (
  SELECT
    product AS product_id,
    m.activity_ts AS activity_ts,
    m.revenue_impact::DOUBLE AS revenue_impact,
    m.activity,
    JSON_EXTRACT_SCALAR(feature_json, '$.employee_agency') AS channel,
    JSON_EXTRACT_SCALAR(feature_json, '$.produktbetegnelsetype') AS segment /* to_hex(md5(to_utf8(json_extract_scalar(m.feature_json, '$.seller_fullname')))) as segment */
  FROM sdp.sales_dk.int_sales_activity2 AS m
  WHERE
    m.activity = 'offered'
    AND m.activity_ts BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
), cte_grouping_sets_prep AS (
  SELECT
    DATE_TRUNC('MONTH', activity_ts) AS metric_month,
    'Total' AS total_object,
    CONCAT('{"dim_name": "segment", "dim_value": "', segment, '"}') AS combination_1,
    CONCAT('{"dim_name": "channel", "dim_value": "', channel, '"}') AS combination_2,
    revenue_impact
  FROM cte_prep
  WHERE
    activity_ts::TIMESTAMP(6) BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
), cte_grouping_sets AS (
  SELECT
    metric_month,
    combination_1,
    combination_2,
    total_object,
    GROUPING(combination_1) AS combination_1_bit,
    GROUPING(combination_2) AS combination_2_bit,
    GROUPING(total_object) AS total_bit,
    COUNT(1) AS metric_value
  FROM cte_grouping_sets_prep
  GROUP BY
    GROUPING SETS (
      (metric_month, combination_1),
      (metric_month, combination_2),
      (metric_month, total_object)
    )
), cte_final AS (
  SELECT
    'mart__cube__product_offered' AS metric_model,
    'activity_ts' AS anchor_date, /* False as is_snapshot_reliant_metric, */
    'month' AS date_grain,
    metric_month AS metric_date,
    CASE
      WHEN combination_1_bit = 0
      THEN COALESCE(JSON_EXTRACT_SCALAR(combination_1, '$.dim_name'), 'null')
      WHEN combination_2_bit = 0
      THEN COALESCE(JSON_EXTRACT_SCALAR(combination_2, '$.dim_name'), 'null')
      WHEN total_bit = 0
      THEN 'Total'
    END AS slice_dimension,
    CASE
      WHEN combination_1_bit = 0
      THEN COALESCE(JSON_EXTRACT_SCALAR(combination_1, '$.dim_value'), 'null')
      WHEN combination_2_bit = 0
      THEN COALESCE(JSON_EXTRACT_SCALAR(combination_2, '$.dim_value'), 'null')
      WHEN total_bit = 0
      THEN 'Total'
    END AS slice_value,
    'count()' AS metric_calculation,
    metric_value
  FROM cte_grouping_sets
)
SELECT
  *
FROM cte_final
