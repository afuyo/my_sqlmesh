MODEL (
  name sales_dk.mart__cube__revenue_new__cont__AP,
  kind FULL,
  start '2024-01-01'
);

WITH cte_prep AS (
  SELECT
    product AS product_id,
    m.activity_ts AS activity_ts,
    m.revenue_impact::DOUBLE AS revenue_impact,
    m.first_before_revenue_impact::DOUBLE AS first_before_revenue_impact,
    m.revenue_impact::DOUBLE - COALESCE(m.first_before_revenue_impact::DOUBLE, m.revenue_impact::DOUBLE) AS revenue_diff,
    m.activity,
    employee_agency AS channel,
    produktbetegnelsetype AS segment
  FROM sales_dk.mart__first_before__revenue AS m
  WHERE
    1 = 1
    AND m.revenue_impact::DOUBLE - COALESCE(m.first_before_revenue_impact::DOUBLE, m.revenue_impact::DOUBLE) < 0
), cte_grouping_sets_prep AS (
  SELECT
    DATE_TRUNC('MONTH', activity_ts) AS metric_month,
    'Total' AS total_object,
    CONCAT('{"dim_name": "segment", "dim_value": "', segment, '"}') AS combination_1,
    CONCAT('{"dim_name": "channel", "dim_value": "', channel, '"}') AS combination_2,
    revenue_diff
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
    SUM(revenue_diff) AS metric_value
  FROM cte_grouping_sets_prep
  GROUP BY
    GROUPING SETS (
      (metric_month, combination_1),
      (metric_month, combination_2),
      (metric_month, total_object)
    )
), cte_final AS (
  SELECT
    'mart_cube_new_revenue' AS metric_model,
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
    'sum(revenue_impact)' AS metric_calculation,
    metric_value
  FROM cte_grouping_sets
)
SELECT
  *
FROM cte_final
