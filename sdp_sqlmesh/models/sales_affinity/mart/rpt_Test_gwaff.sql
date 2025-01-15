MODEL (
  name sales_affinity.rpt_Testgwaff,
  kind FULL
);

SELECT
  *
FROM w41.sales_affinity.int_productagreement_inforce_stream
WHERE
  product = 'W100000000159'
