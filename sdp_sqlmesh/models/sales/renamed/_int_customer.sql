MODEL (
  name sales._int_customer,
  kind VIEW
);

@DEF(prefix, 'customer_');

SELECT
  @prefix_columns(sales.int_customer, @prefix),
  meta_load_dts
FROM sales.int_customer
