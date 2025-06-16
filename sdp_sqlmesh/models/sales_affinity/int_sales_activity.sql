/* This file is manually added by Pernilla Irevång JUne 16th-25 */
MODEL (
  name sales_affinity.int_sales_activity,
  kind VIEW
);

SELECT
  *
FROM sales_affinity.int_productagreement_newsales_stream
UNION ALL
SELECT
  *
FROM sales_affinity.int_productagreement_policychange_stream
UNION ALL
SELECT
  *
FROM sales_affinity.int_productagreement_renewedsales_stream
UNION ALL
SELECT
  *
FROM sales_affinity.int_productagreement_cancelled_stream
