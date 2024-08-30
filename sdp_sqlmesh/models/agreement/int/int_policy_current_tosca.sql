MODEL (
  name agreement.int_policy_current_tosca,
  kind VIEW
);

SELECT
  insuranceagreement_identifier,
  MAX(insuranceagreement_effectiveperiodstart) AS insuranceagreement_effectiveperiodstart
FROM iceberg.agreement.enr_insuranceagreement
WHERE
  insuranceagreement_txmetasource = 'TOSCA'
  AND insuranceagreement_typename = 'POLICY'
  AND insuranceagreement_txmetachange <> 'Delete'
GROUP BY
  insuranceagreement_identifier
