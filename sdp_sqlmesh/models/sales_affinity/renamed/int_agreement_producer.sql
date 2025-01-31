/* This file is manually added by Pernilla Irevång 9 dec-24 */
MODEL (
  name sales_affinity.int_agreement_producer,
  kind VIEW
);

@DEF(prefix, 'organization_');

SELECT
  @prefix_columns(sales_affinity.int_pre_agreement_producer, @prefix),
  meta_load_dts
FROM sales_affinity.int_pre_agreement_producer
