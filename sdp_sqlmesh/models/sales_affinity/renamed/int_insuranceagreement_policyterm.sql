/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_insuranceagreement_policyterm,
  kind VIEW
);

@DEF(prefix, 'policyterm_');

SELECT
  @prefix_columns(w41.sales_affinity.int_insuranceagreement, @prefix),
  meta_load_dts
FROM w41.sales_affinity.int_insuranceagreement
WHERE
  int_insuranceagreement.insuranceagreement_typename = 'Policy Term Agreement'
