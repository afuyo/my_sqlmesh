MODEL (
  name sales_affinity.rpt_gwaff_test,
  kind VIEW
);

SELECT
  COUNT(*) AS totalRecords,
  COUNT(DISTINCT Product) AS totalPolicies,
  Policy_Status_Code,
  Policy_Status_Name
FROM sales_affinity.rpt_gwaff_sales
GROUP BY
  Policy_Status_Code,
  Policy_Status_Name
