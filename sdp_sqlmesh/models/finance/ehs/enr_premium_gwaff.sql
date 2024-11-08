/* This file is manually added by Pernilla Irevång oct 30th */
MODEL (
  name finance.enr_premium_gwaff,
  kind VIEW
);

@DEF(prefix, 'premium_');

SELECT
  @prefix_columns(w41.finance.rhs_premium_gwaff, @prefix),
  meta_load_dts
FROM w41.finance.rhs_premium_gwaff
