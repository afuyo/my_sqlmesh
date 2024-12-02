/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_premium_provspec_coverage,
  kind VIEW
);

@DEF(prefix, 'covprem_');

SELECT
  @prefix_columns(w41.sales_affinity.int_pre_premium_provspec, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_pre_premium_provspec
