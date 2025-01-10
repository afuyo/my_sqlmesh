/* This file is manually added by Pernilla Irevång jan-25 */
MODEL (
  name sales_affinity.int_product,
  kind VIEW
);

@DEF(prefix, 'product_');

SELECT
  @prefix_columns(w41.sales_affinity.int_pre_configuredproduct, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_pre_configuredproduct
WHERE
  productspecification_kindofelementname = 'Product'
