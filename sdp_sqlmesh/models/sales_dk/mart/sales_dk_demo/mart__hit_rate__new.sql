MODEL (
  name sales_dk.mart__hit_rate__new,
  kind VIEW,
  start '2024-01-01'
);

WITH cohort AS (
  SELECT
    DATE_TRUNC('MONTH', activity_ts) AS activity_ts,
    produktbetegnelsetype,
    SUM(count_quoted::DOUBLE) AS count_quoted,
    COUNT()::DOUBLE AS count,
    COUNT()::DOUBLE / SUM(count_quoted::DOUBLE) AS metric_value
  FROM sales_dk.mart__agg_before__inforce
  WHERE
    product IN ('6055004709730', '7720000384029', '8200023338539', '8804003107189', '6800010403210')
  GROUP BY
    1,
    2
), final AS (
  SELECT
    *
  FROM cohort
)
SELECT
  *
FROM final
