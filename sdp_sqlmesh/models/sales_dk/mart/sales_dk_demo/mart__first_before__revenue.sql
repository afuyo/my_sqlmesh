MODEL (
  name sales_dk.mart__first_before__revenue,
  kind FULL,
  start '2024-01-01',
  description 'can be used for contration and expansion calculation on premiums'
);

WITH cohort0 AS (
  SELECT
    activity_id,
    ts AS activity_timestamp,
    activity,
    anonymous_product_id,
    product,
    activity_ts,
    activity_occurrence,
    revenue_impact,
    produktbetegnelsetype,
    employee_agency,
    insurance_agreement_kind,
    tilgangtype,
    ts AS join_ts,
    activity_id AS join_cohort_id,
    product AS join_product,
    activity AS join_cohort_activity,
    activity_repeated_at AS join_cohort_next_ts
  FROM sales_dk.mart__inforce
  WHERE
    1 = 1
  UNION ALL
  SELECT
    activity_id,
    ts AS activity_timestamp,
    activity,
    anonymous_product_id,
    product,
    activity_ts,
    activity_occurrence,
    revenue_impact,
    produktbetegnelsetype,
    employee_agency,
    insurance_agreement_kind,
    tilgangtype,
    ts AS join_ts,
    activity_id AS join_cohort_id,
    product AS join_product,
    activity AS join_cohort_activity,
    activity_repeated_at AS join_cohort_next_ts
  FROM sales_dk.mart__renewed
  WHERE
    1 = 1
), cohort AS (
  SELECT
    *,
    LAG(anonymous_product_id) OVER (PARTITION BY product ORDER BY activity_timestamp) AS join_anonymous_product_id
  FROM cohort0
  WHERE
    1 = 1
), append_first_before AS (
  SELECT
    join_product,
    join_cohort_id,
    join_cohort_activity,
    cs.ts AS first_before_ts /* first use max() for last */
  FROM cohort AS c
  INNER JOIN sales_dk.int_sales_activity2 AS cs
    ON "c"."join_product" = "cs"."product"
    AND "c"."join_cohort_activity" = cs.activity
    AND c.join_anonymous_product_id = cs.anonymous_product_id
  WHERE
    cs.activity IN ('inforce', 'renewed')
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
    ON f.product = aplb.join_product
    AND f.ts = aplb.first_before_ts
    AND f.activity = aplb.join_cohort_activity
  WHERE
    f.activity IN ('inforce', 'renewed')
), final AS (
  SELECT
    c.activity_ts,
    c.product,
    c.activity,
    c.anonymous_product_id,
    c.activity_occurrence,
    c.produktbetegnelsetype,
    c.employee_agency,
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
