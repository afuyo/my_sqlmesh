MODEL (
  name sales_affinity.rpt_Testgwaff,
  kind FULL
);

SELECT
  *
FROM sales_affinity.int_productagreement_inforce_stream
WHERE
  product = 'W100000000159'
