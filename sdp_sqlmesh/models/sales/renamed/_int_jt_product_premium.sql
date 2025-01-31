MODEL (
  name sales._int_jt_product_premium,
  kind VIEW
);

@DEF(prefix, '_');

SELECT
  @prefix_columns(sales.int_jt_product_premium, @prefix),
  meta_load_dts
FROM sales.int_jt_product_premium
