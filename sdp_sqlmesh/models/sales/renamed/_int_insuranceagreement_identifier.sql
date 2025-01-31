MODEL (
  name sales._int_insuranceagreement_identifier,
  kind VIEW
);

@DEF(prefix, '_');

SELECT
  @prefix_columns(sales.int_insuranceagreement_identifier, @prefix),
  meta_load_dts
FROM sales.int_insuranceagreement_identifier
