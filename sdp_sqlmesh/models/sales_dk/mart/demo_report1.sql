MODEL (
  name sales_dk.demo_report1,
  kind VIEW
);

WITH base AS (
  SELECT
    *,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS next_revenue,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts) AS prev_revenue
  FROM sdp.sales_dk.int_sales_activity
  WHERE
    product = '6055003903894'
  ORDER BY
    ts
)
SELECT
  *
FROM base
