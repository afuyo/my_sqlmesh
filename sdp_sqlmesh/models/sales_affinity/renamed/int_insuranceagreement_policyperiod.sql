/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_insuranceagreement_policyperiod,
  kind VIEW
);

@DEF(prefix, 'policyperiod_');

SELECT
  @prefix_columns(sales_affinity.int_pre_insuranceagreement_policyperiod, @prefix),
  meta_load_dts
FROM sales_affinity.int_pre_insuranceagreement_policyperiod
WHERE
  int_pre_insuranceagreement_policyperiod.insuranceagreement_typename = 'Policy Period Agreement'
