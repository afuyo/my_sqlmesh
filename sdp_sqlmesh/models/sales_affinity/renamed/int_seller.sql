/* This file is manually added by Pernilla Irevång 9 dec-24 */
MODEL (
  name sales_affinity.int_seller,
  kind VIEW
);

@DEF(prefix, 'seller_');

SELECT
  @prefix_columns(w41.sales_affinity.int_pre_seller, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_pre_seller
