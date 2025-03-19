/* This file is manually added by Pernilla Irevång nov-24 */
MODEL (
  name sales_affinity.int_party_parentorg,
  kind VIEW
);

@DEF(prefix, 'parentorg_');

SELECT
  @prefix_columns(sales_affinity.int_pre_party_parentorg, @prefix),
  meta_load_dts
FROM sales_affinity.int_pre_party_parentorg
