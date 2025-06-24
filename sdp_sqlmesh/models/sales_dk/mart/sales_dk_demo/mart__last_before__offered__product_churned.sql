MODEL (
  name sales_dk.mart__last_before__offered__product_churned,
  kind FULL,
  start '2024-01-01'
);

WITH cohort /* AND product = '6055003477075' */ AS (
  SELECT
    activity_id,
    ts AS activity_timestamp,
    activity,
    product,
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
  FROM sales_dk.int_sales_activity2
  WHERE
    1 = 1 AND activity = 'churned'
), append_last_before AS (
  SELECT
    join_product,
    join_cohort_id,
    MAX(cs.ts) AS last_before_ts /* last use min() for first */
  FROM cohort AS c
  INNER JOIN sales_dk.int_sales_activity2 AS cs
    ON c.join_product = cs.product AND cs.ts <= join_ts /* before */
  WHERE
    cs.activity = 'offered'
  GROUP BY
    1,
    2
), append_last_before__features /* and f.product = '6055003477075' */ AS (
  SELECT
    aplb.join_product,
    aplb.join_cohort_id,
    aplb.last_before_ts,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.produktbetegnelsetype') AS produktbetegnelsetype,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.insurance_agreement_kind') AS insurance_agreement_kind,
    JSON_EXTRACT_SCALAR(f.feature_json, '$.tilgangtype') AS tilgangtype,
    f.activity,
    f.revenue_impact,
    f.activity_ts
  FROM sales_dk.int_sales_activity2 AS f
  INNER JOIN append_last_before AS aplb
    ON f.product = aplb.join_product AND f.ts = aplb.last_before_ts
  WHERE
    f.activity = 'offered'
), final AS (
  SELECT
    c.activity_ts,
    c.product,
    c.activity,
    c.activity_occurrence,
    c.produktbegnelsetype,
    c.tilgangtype,
    c.insurance_agreement_kind,
    c.revenue_impact,
    fe.activity_ts AS last_before_activity_ts,
    fe.activity AS last_before_activity,
    fe.revenue_impact AS last_before_revenue_impact, /* fe.last_before_ts, */
    fe.produktbetegnelsetype AS last_before_produktbetegnelsetype,
    fe.insurance_agreement_kind AS last_before_insurance_agreement_kind,
    fe.tilgangtype AS last_before_tilgangtype
  FROM cohort AS c
  LEFT OUTER JOIN append_last_before__features AS fe
    ON c.join_product = fe.join_product AND c.join_cohort_id = fe.join_cohort_id
)
SELECT
  *
FROM final
