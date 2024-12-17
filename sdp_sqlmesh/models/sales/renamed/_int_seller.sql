MODEL (
  name sales._int_seller,
  kind VIEW
);

@DEF(prefix, 'seller_');

SELECT
  @prefix_columns(w41.sales.int_seller, @prefix),
  meta_load_dts
FROM w41.sales.int_seller
