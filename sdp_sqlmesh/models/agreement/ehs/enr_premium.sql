MODEL (
  name agreement.enr_premium,
  kind VIEW
);

@DEF(prefix, 'premium_');

SELECT
  @prefix_columns(iceberg.agreement.stg_premium_tosca, @prefix),
  meta_load_dts
FROM iceberg.agreement.stg_premium_tosca
