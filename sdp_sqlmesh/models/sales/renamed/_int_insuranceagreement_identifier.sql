MODEL (
  name sales._int_insuranceagreement_identifier,
  kind VIEW
);

@DEF(prefix, '_');

SELECT
  @prefix_columns(w41.sales.int_insuranceagreement_identifier, @prefix),
  meta_load_dts
FROM w41.sales.int_insuranceagreement_identifier
