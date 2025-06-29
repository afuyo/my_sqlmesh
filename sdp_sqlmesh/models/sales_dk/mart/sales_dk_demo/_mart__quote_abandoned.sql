MODEL (
  name sales_dk.mart__quote_abandoned,
  kind VIEW,
  start '2024-01-01'
);

WITH cte_prep AS (
  SELECT
    activity_id AS activity_id,
    product AS product_id,
    product AS product,
    m.activity_ts AS activity_ts,
    m.ts AS ts,
    m.revenue_impact::DOUBLE AS revenue_impact,
    m.anonymous_product_id,
    m.activity,
    m.activity_occurrence,
    m.activity_repeated_at,
    JSON_EXTRACT_SCALAR(feature_json, '$.produktbetegnelsetype') AS produktbetegnelsetype,
    JSON_EXTRACT_SCALAR(feature_json, '$.employee_agency') AS employee_agency,
    JSON_EXTRACT_SCALAR(feature_json, '$.employee_name') AS employee_name,
    JSON_EXTRACT_SCALAR(feature_json, '$.insurance_agreement_kind') AS insurance_agreement_kind,
    JSON_EXTRACT_SCALAR(feature_json, '$.tilgangtype') AS tilgangtype
  FROM sdp.sales_dk.int_sales_activity2 AS m
  WHERE
    m.activity = 'quote abandoned'
    AND m.activity_ts BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
    AND m.activity_occurrence = (
      SELECT
        MAX(activity_occurrence)
      FROM sdp.sales_dk.int_sales_activity2 AS m2
      WHERE
        m2.product = m.product
        AND m2.activity = 'quote abandoned'
        AND m2.activity_ts BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
        AND m2.anonymous_product_id = m.anonymous_product_id
    )
), final AS (
  SELECT
    *
  FROM cte_prep
)
SELECT
  *
FROM final
