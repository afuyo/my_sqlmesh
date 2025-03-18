MODEL (
  name agreement.enr_tosca_policy_all,
  kind VIEW
);

WITH pol AS (
  SELECT
    *,
    DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    'POLICY' AS insuranceagreement_typename
  FROM agreement.enr_POL_CS
), prepol AS (
  SELECT
    *,
    DATE_PARSE(t1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    'PREPOLICY' AS insuranceagreement_typename
  FROM agreement.enr_PREPOL_CS
), pol_h AS (
  SELECT
    *,
    DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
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
