MODEL (
  name sales._int_customer,
  kind VIEW
);

@DEF(prefix, '_');

SELECT
  @prefix_columns(w41.sales.int_customer, @prefix),
  meta_load_dts
FROM w41.sales.int_customer
