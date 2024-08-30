MODEL (
  name agreement.int_insuranceagreement_bridge,
  kind VIEW
);

SELECT
  insuranceagreement_id_parent,
  insuranceagreement_typename_parent,
  insuranceagreement_id_child,
  insuranceagreement_typename_child,
  insuranceagreement_txmetasource
FROM iceberg.agreement.int_product_agreement_bridge_prod_agr_children_pms
UNION ALL
SELECT
  insuranceagreement_id_parent,
  insuranceagreement_typename_parent,
  insuranceagreement_id_child,
  insuranceagreement_typename_child,
  insuranceagreement_txmetasource
FROM iceberg.agreement.int_policy_bridge_children_tosca
