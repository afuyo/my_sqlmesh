MODEL (
  name sales._int_jt_product_premium,
  kind VIEW
);

@DEF(prefix, '_');

SELECT
  @prefix_columns(w41.sales.int_jt_product_premium, @prefix),
  meta_load_dts
FROM w41.sales.int_jt_product_premium
