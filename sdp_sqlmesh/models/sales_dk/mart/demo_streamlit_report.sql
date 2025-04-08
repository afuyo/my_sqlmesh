MODEL (
  name sales_dk.demo_streamlit_report,
  kind VIEW
);

WITH base AS (
  SELECT
    ts,
    meta_load_dts,
    product,
    activity,
    anonymous_product_id,
    revenue_impact,
    activity_occurrence,
    activity_repeated_at,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS next_revenue,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts) AS prev_revenue,
    JSON_EXTRACT_SCALAR(feature_json, '$.seller__username') AS logonID,
    JSON_EXTRACT_SCALAR(feature_json, '$.insurance_agency__identifier') AS tegningsagentur,
    feature_json
  FROM sdp.sales_dk.int_sales_activity
  /* from sdp.sales_dk__313_tegningsagentur_sales_dk.int_sales_activity */
  WHERE
    product = '6050061008967'
    AND /* product = '6050053102987' */ /*  product= '6200020244604' */ /* and json_extract_scalar(feature_json,'$.insuranceagreement_typename') in ('PREPOLICY','POLICY') */ activity = 'quoted'
), report AS (
  SELECT
    ts,
    product,
    LAG(meta_load_dts) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS bhanddato,
    LAG(tegningsagentur) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS tegningsagentur,
    LAG(logonID) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS logonID,
    COALESCE(next_revenue::INTEGER, 0) - revenue_impact::INTEGER AS total
  FROM base
), final AS (
  SELECT
    *
  FROM report
  ORDER BY
    ts
)
SELECT
  *
FROM final
WHERE
  NOT bhanddato IS NULL
