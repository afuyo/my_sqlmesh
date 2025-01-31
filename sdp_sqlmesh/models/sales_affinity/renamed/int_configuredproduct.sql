/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_configuredproduct,
  kind VIEW
);

@DEF(prefix, 'confproduct_');

SELECT
  @prefix_columns(sales_affinity.int_pre_configuredproduct, @prefix),
  meta_load_dts
FROM sales_affinity.int_pre_configuredproduct
WHERE
  productspecification_kindofelementname = 'Product'
