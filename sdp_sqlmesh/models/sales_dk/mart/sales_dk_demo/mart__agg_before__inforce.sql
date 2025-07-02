MODEL (
  name sales_dk.mart__agg_before__inforce,
  kind FULL,
  start '2024-01-01'
);

WITH cohort AS (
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
    activity_repeated_at AS join_cohort_next_ts
  FROM sales_dk.mart__inforce
), aggregate_inforce_before AS (
  SELECT
    join_product,
    join_cohort_id,
    COUNT(cs.ts) AS count_quoted
  FROM cohort AS c
  INNER JOIN sales_dk.mart__quoted AS cs
    ON c.join_product = cs.product AND cs.ts <= join_ts
  WHERE
    cs.activity = 'quoted' /* -redundant remove when description is in place */
  GROUP BY
    1,
    2
), final AS (
  SELECT
    c.activity_timestamp,
    c.activity_ts,
    c.product,
    c.activity,
    c.employee_agency,
    c.activity_occurrence,
    c.produktbetegnelsetype,
    c.tilgangtype,
    c.insurance_agreement_kind,
    c.join_cohort_id,
    fe.count_quoted
  FROM cohort AS c
  LEFT OUTER JOIN aggregate_inforce_before AS fe
    ON c.join_product = fe.join_product AND c.join_cohort_id = fe.join_cohort_id
)
SELECT
  *
FROM final
