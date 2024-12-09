/* This file is manually added by Pernilla Irevång 9 dec-24 */
MODEL (
  name sales_affinity.int_agreement_producer,
  kind VIEW
);

@DEF(prefix, 'organization_');

SELECT
  @prefix_columns(w41.sales_affinity.int_pre_agreement_producer, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_pre_agreement_producer
