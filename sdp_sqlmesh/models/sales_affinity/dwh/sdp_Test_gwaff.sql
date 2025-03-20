MODEL (
  name sales_affinity.sdp_Test_gwaff, /* in dbt there is a reference to oracle and not sales_affinity */
  kind FULL
);

/* select * from oracle.sdp_access.sdp_claim_activity_dk where activity_id = 'GWDK.ID|GwdkContextHistory:7468799' */
SELECT
  activity_id::VARCHAR(255) AS activity_id, /* ,cast(ts	AS timestamp(3)) as ts */
  ts,
  product::VARCHAR(255) AS product,
  activity::VARCHAR(255) AS activity,
  anonymous_product_id::VARCHAR(255) AS anonymous_product_id,
  revenue_impact::VARCHAR(255) AS revenue_impact,
  activity_occurrence::VARCHAR(255) AS activity_occurrence, /* ,cast(activity_repeated_at as timestamp(3)) as activity_repeated_at */
  activity_repeated_at
FROM sales_affinity.rpt_Testgwaff
