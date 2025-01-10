/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_productgroup,
  kind VIEW
);

@DEF(prefix, 'productgroup_');

SELECT
  @prefix_columns(w41.sales_affinity.int_pre_configuredproduct, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_pre_configuredproduct
WHERE
  productspecification_kindofelementname = 'Product Group'
