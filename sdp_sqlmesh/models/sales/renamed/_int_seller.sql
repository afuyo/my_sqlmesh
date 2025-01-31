MODEL (
  name sales._int_seller,
  kind VIEW
);

@DEF(prefix, 'seller_');

SELECT
  @prefix_columns(sales.int_seller, @prefix),
  meta_load_dts
FROM sales.int_seller
