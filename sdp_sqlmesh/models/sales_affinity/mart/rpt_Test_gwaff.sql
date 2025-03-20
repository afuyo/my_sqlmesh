MODEL (
  name sales_affinity.rpt_Testgwaff,
  kind FULL
);

SELECT
  *
FROM sales_affinity.int_sales_activity
WHERE
  product = 'W100000000159'
