MODEL (
  name agreement.int_policy_bridge_children_tosca,
  kind FULL
);

SELECT
  PRODAGR.insuranceagreement_id AS insuranceagreement_id_parent,
  PRODAGR.insuranceagreement_identifier,
  PRODAGR.insuranceagreement_version,
  PRODAGR.insuranceagreement_effectiveperiodstart,
  PRODAGR.insuranceagreement_effectiveperiodend,
  PRODAGR.insuranceagreement_typename AS insuranceagreement_typename_parent,
  PRODAGR_CHILDREN.insuranceagreement_id AS insuranceagreement_id_child,
  PRODAGR_CHILDREN.insuranceagreement_identifier AS insuranceagreement_identifier_child,
  PRODAGR_CHILDREN.insuranceagreement_version AS insuranceagreement_version_child,
  PRODAGR_CHILDREN.insuranceagreement_effectiveperiodstart AS insuranceagreement_effectiveperiodstart_child,
  PRODAGR_CHILDREN.insuranceagreement_effectiveperiodend AS insuranceagreement_effectiveperiodend_child,
  PRODAGR_CHILDREN.insuranceagreement_txmetachange AS insuranceagreement_txmetachange_child,
  PRODAGR_CHILDREN.insuranceagreement_typename AS insuranceagreement_typename_child,
  PRODAGR.insuranceagreement_txmetasource
FROM iceberg.agreement.enr_insuranceagreement AS PRODAGR
INNER JOIN iceberg.agreement.int_policy_current_tosca AS current_policy
  ON (
    current_policy.insuranceagreement_identifier = PRODAGR.insuranceagreement_identifier
    AND current_policy.insuranceagreement_effectiveperiodstart = prodagr.insuranceagreement_effectiveperiodstart
  )
LEFT OUTER JOIN iceberg.agreement.enr_insuranceagreement AS PRODAGR_CHILDREN
  ON (
    PRODAGR.insuranceagreement_identifier = PRODAGR_CHILDREN.insuranceagreement_identifier
  )
WHERE
  UPPER(PRODAGR.insuranceagreement_typename) = 'POLICY'
  AND PRODAGR.insuranceagreement_txmetasource = 'TOSCA'
  AND prodagr_children.insuranceagreement_txmetachange <> 'Delete'
  AND prodagr_children.insuranceagreement_txmetasource = 'TOSCA'
  AND UPPER(prodagr_children.insuranceagreement_typename) = 'POLICY'
  AND prodagr.insuranceagreement_txmetachange <> 'Delete'
