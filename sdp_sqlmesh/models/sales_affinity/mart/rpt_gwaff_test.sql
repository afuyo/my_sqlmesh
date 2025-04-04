MODEL (
  name sales_affinity.rpt_gwaff_test,
  kind VIEW
);

SELECT
  COUNT(*) AS totalRecords,
  COUNT(DISTINCT Product) AS totalPolicies
FROM sales_affinity.rpt_gwaff_sales
