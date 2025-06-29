MODEL (
  name sales_dk.mart__first_before__renewed,
  kind FULL,
  start '2024-01-01'
);

WITH cohort AS (
  SELECT
    activity_id,
    ts AS activity_timestamp,
    activity,
    product,
    anonymous_product_id,
    activity_ts,
    activity_occurrence,
    revenue_impact,
    JSON_EXTRACT_SCALAR(feature_json, '$.produktbetegnelsetype') AS produktbegnelsetype,
    JSON_EXTRACT_SCALAR(feature_json, '$.insurance_agreement_kind') AS insurance_agreement_kind,
    JSON_EXTRACT_SCALAR(feature_json, '$.tilgangtype') AS tilgangtype,
    ts AS join_ts,
    activity_id AS join_cohort_id,
    product AS join_product,
    activity_repeated_at AS join_cohort_next_ts
  FROM sales_dk.int_sales_activity2 AS m
  WHERE
    1 = 1
    AND activity = 'renewed'
    AND m.activity_occurrence = (
      SELECT
        MAX(activity_occurrence)
      FROM sdp.sales_dk.int_sales_activity2 AS m2
      WHERE
        m2.product = m.product
        AND m2.activity = 'renewed'
        AND m2.activity_ts BETWEEN '2024-01-01'::DATE AND CURRENT_DATE + INTERVAL '30' DAY
        AND m2.anonymous_product_id = m.anonymous_product_id
    )
), append_first_before AS (
  SELECT
    join_product,
    join_cohort_id,
    MIN(cs.ts) AS first_before_ts /* first use max() for last */
  FROM cohort AS c
  INNER JOIN sales_dk.int_sales_activity2 AS cs
    ON c.join_product = cs.product AND cs.ts <= join_ts /* before */
  WHERE
    cs.activity = 'renewed'
  GROUP BY
    1,
    2
), append_first_before__features /* and f.product = '6055003477075' */ AS (
  SELECT
    aplb.join_product,
    aplb.join_cohort_id,
    aplb.first_before_ts,
    f.anonymous_product_id AS first_before__anonymous_prodcut_id,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.produktbetegnelsetype') AS produktbetegnelsetype,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.insurance_agreement_kind') AS insurance_agreement_kind,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.tilgangtype') AS tilgangtype,
    f.activity,
    f.revenue_impact,
    f.activity_ts
  FROM sales_dk.int_sales_activity2 AS f
  INNER JOIN append_first_before AS aplb
    ON f.product = aplb.join_product AND f.ts = aplb.first_before_ts
  WHERE
    f.activity = 'renewed'
), final AS (
  SELECT
    c.activity_ts,
    c.product,
    c.activity,
    c.anonymous_product_id,
    c.activity_occurrence,
    c.produktbegnelsetype,
    c.tilgangtype,
    c.insurance_agreement_kind,
    c.revenue_impact,
    fe.activity_ts AS first_before_activity_ts,
    fe.activity AS first_before_activity,
    fe.revenue_impact AS first_before_revenue_impact, /* fe.first_before_ts, */
    fe.produktbetegnelsetype AS first_before_produktbetegnelsetype,
    fe.insurance_agreement_kind AS first_before_insurance_agreement_kind,
    fe.tilgangtype AS first_before_tilgangtype,
    fe.first_before__anonymous_prodcut_id AS first_before__anonymous_prodcut_id
  FROM cohort AS c
  LEFT OUTER JOIN append_first_before__features AS fe
    ON c.join_product = fe.join_product AND c.join_cohort_id = fe.join_cohort_id
)
SELECT
  *
FROM final
WHERE
  NOT first_before_activity IS NULL
