MODEL (
  name sales_dk.mart__cube__last_before__offered__prodcut_churned,
  kind FULL,
  start '2024-01-01'
);

WITH cte_prep AS (
  SELECT
    product AS product_id,
    m.activity_ts AS activity_ts,
    m.revenue_impact::DOUBLE AS revenue_impact,
    m.last_before_revenue_impact::DOUBLE AS last_before_revenue_impact,
    m.activity,
    m.tilgangtype AS channel,
    m.produktbegnelsetype AS segment
  FROM sdp.sales_dk.mart__last_before__quoted__product_churned AS m
  WHERE
    m.activity = 'churned'
    AND m.last_before_activity = 'offered'
    AND m.activity_ts BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
), cte_grouping_sets_prep AS (
  SELECT
    DATE_TRUNC('MONTH', activity_ts) AS metric_month,
    'Total' AS total_object,
    CONCAT('{"dim_name": "segment", "dim_value": "', segment, '"}') AS combination_1,
    CONCAT('{"dim_name": "channel", "dim_value": "', channel, '"}') AS combination_2,
    revenue_impact,
    last_before_revenue_impact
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
    SUM(revenue_impact) AS metric_value1,
    SUM(last_before_revenue_impact) AS metric_value2
  FROM cte_grouping_sets_prep
  GROUP BY
    GROUPING SETS (
      (metric_month, combination_1),
      (metric_month, combination_2),
      (metric_month, total_object)
    )
), cte_final AS (
  SELECT
    'mart__cube__product_renewed' AS metric_model,
    'activity_ts' AS anchor_date,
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
    'sum(revenue_impact)' AS metric_calculation,
    metric_value1 AS metric_value1,
    metric_value2 AS metric_value2
  FROM cte_grouping_sets
)
SELECT
  *
FROM cte_final
