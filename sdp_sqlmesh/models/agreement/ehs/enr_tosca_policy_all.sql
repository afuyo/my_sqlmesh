MODEL (
  name agreement.enr_tosca_policy_all,
  kind VIEW
);

WITH pol AS (
  SELECT
    *,
    'POLICY' AS insuranceagreement_typename
  FROM agreement.enr_POL_CS
), prepol AS (
  SELECT
    *,
    'PREPOLICY' AS insuranceagreement_typename
  FROM agreement.enr_PREPOL_CS
), pol_h AS (
  SELECT
    *,
    'POLICY_H' AS insuranceagreement_typename
  FROM agreement.enr_POL_H_CS
)
SELECT
  *
FROM pol
UNION ALL
SELECT
  *
FROM prepol
UNION ALL
SELECT
  *
FROM pol_h
