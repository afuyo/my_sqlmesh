MODEL (
  name sales_dk.demo_report_cov_prod,
  kind VIEW
);

WITH base AS (
  SELECT
    *, /* JSON_EXTRACT(feature_json,'$.premium_detail') AS premium_json */
    JSON_PARSE(JSON_VALUE(feature_json, 'lax $.premium')) AS premium_json
  FROM sdp.sales_dk.int_sales_activity
  WHERE
    product = '6055003903894'
  ORDER BY
    ts
)
SELECT
  activity_id,
  ts,
  product,
  activity,
  anonymous_product_id,
  revenue_impact,
  activity_occurrence,
  activity_repeated_at,
  JSON_EXTRACT_SCALAR(premium, '$.coveragespecification_productcode') AS premium_txtypecode,
  JSON_EXTRACT_SCALAR(premium, '$.premium_id') AS premium_id,
  JSON_EXTRACT_SCALAR(premium, '$.premium_amount_net') AS premium_amount_net,
  JSON_EXTRACT_SCALAR(premium, '$.premium_amount_gross') AS premium_amount_gross
FROM base
CROSS JOIN UNNEST(premium_json::ARRAY(JSON)) AS t(premium)
