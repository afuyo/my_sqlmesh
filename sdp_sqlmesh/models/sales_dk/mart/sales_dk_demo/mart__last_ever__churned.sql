MODEL (
  name sales_dk.mart__last_ever__churned,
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
  WHERE
    1 = 1 AND activity = 'inforce'
), append_last_ever AS (
  SELECT
    join_product,
    join_cohort_id,
    MAX(cs.ts) AS last_ever_ts /* last use min() for first */
  FROM cohort AS c
  INNER JOIN sales_dk.mart__churned AS cs
    ON c.join_product = cs.product
  WHERE
    1 = 1 AND cs.activity = 'churned'
  GROUP BY
    1,
    2
), append_last_ever__features AS (
  SELECT
    aple.join_product,
    aple.join_cohort_id,
    aple.last_ever_ts,
    f.produktbetegnelsetype,
    f.insurance_agreement_kind,
    f.employee_agency,
    f.tilgangtype,
    f.activity,
    f.anonymous_product_id AS last_ever__anonymous_prodcut_id,
    f.revenue_impact,
    f.activity_ts
  FROM sales_dk.mart__churned AS f
  INNER JOIN append_last_ever AS aple
    ON f.product = aple.join_product AND f.ts = aple.last_ever_ts
  WHERE
    1 = 1 AND f.activity = 'churned'
), final AS (
  SELECT
    c.activity_ts,
    c.product,
    c.activity,
    c.anonymous_product_id,
    c.activity_occurrence,
    c.produktbetegnelsetype,
    c.tilgangtype,
    c.insurance_agreement_kind,
    c.revenue_impact,
    c.employee_agency,
    fe.activity_ts AS last_ever_activity_ts,
    fe.activity AS last_ever_activity,
    fe.revenue_impact AS last_ever_revenue_impact, /* fe.last_ever_ts, */
    fe.produktbetegnelsetype AS last_ever_produktbetegnelsetype,
    fe.insurance_agreement_kind AS last_ever_insurance_agreement_kind,
    fe.tilgangtype AS last_ever_tilgangtype,
    fe.employee_agency AS last_ever_employee_agency,
    fe.last_ever__anonymous_prodcut_id AS last_ever_anonymous_product_id
  FROM cohort AS c
  LEFT OUTER JOIN append_last_ever__features AS fe
    ON c.join_product = fe.join_product AND c.join_cohort_id = fe.join_cohort_id
)
SELECT
  *
FROM final
