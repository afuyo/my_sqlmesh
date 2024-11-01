/* This file is manually added by Pernilla Irevång oct 30th */
MODEL (
  name finance.enr_premium_gwaff,
  kind VIEW
);

@DEF(prefix, 'premium_');

SELECT
  @prefix_columns(iceberg.finance.rhs_premium_gwaff, @prefix),
  meta_load_dts
FROM iceberg.finance.rhs_premium_gwaff
