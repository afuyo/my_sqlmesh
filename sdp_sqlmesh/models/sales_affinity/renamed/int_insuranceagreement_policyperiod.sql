/* This file is manually added by Pernilla Irevång nov-24 */ /* moved the policyperiod filter to the int_pre_insuranceagreement_policyperiod */
MODEL (
  name sales_affinity.int_insuranceagreement_policyperiod,
  kind VIEW
);

@DEF(prefix, 'policyperiod_');

SELECT
  @prefix_columns(sales_affinity.int_pre_insuranceagreement_policyperiod, @prefix),
  meta_load_dts
FROM sales_affinity.int_pre_insuranceagreement_policyperiod
