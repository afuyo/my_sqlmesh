MODEL (
  name finance.enr_premium,
  kind VIEW
);

@DEF(prefix, 'premium_');

SELECT
  @prefix_columns(iceberg.finance.stg_premium, @prefix),
  meta_load_dts
FROM iceberg.finance.stg_premium
