MODEL (
  name sales_dk.demo_report,
  kind VIEW
);

WITH base AS (
  SELECT
    * /* JSON_EXTRACT(feature_json,'$.premium_detail') AS premium_json */
  FROM sdp.sales_dk.int_sales_activity
  WHERE
    product = '6055003903894'
  ORDER BY
    ts
)
SELECT
  *
FROM base
