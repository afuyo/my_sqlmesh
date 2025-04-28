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
  WHERE
    1 = 1
    AND NOT policedekningtype IN ('ULD@', 'HD@D', 'FVS@', 'H3R@', 'Å2@R', 'U5R@', 'L3R@', 'LBS@', 'H4R@', 'BUR@', 'Å2@V', 'BD@D', 'HER@', 'R@RS', 'LUR@', 'FD@D', 'H5R@')
), prepol AS (
  SELECT
    *,
    DATE_PARSE(t1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    'PREPOLICY' AS insuranceagreement_typename
  FROM agreement.enr_PREPOL_CS
  WHERE
    1 = 1
    AND NOT policedaekningtype IN ('ULD@', 'HD@D', 'FVS@', 'H3R@', 'Å2@R', 'U5R@', 'L3R@', 'LBS@', 'H4R@', 'BUR@', 'Å2@V', 'BD@D', 'HER@', 'R@RS', 'LUR@', 'FD@D', 'H5R@')
), pol_h AS (
  SELECT
    *,
    DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    'POLICY_H' AS insuranceagreement_typename
  FROM agreement.enr_POL_H_CS
  WHERE
    1 = 1
    AND NOT policedekningtype IN ('ULD@', 'HD@D', 'FVS@', 'H3R@', 'Å2@R', 'U5R@', 'L3R@', 'LBS@', 'H4R@', 'BUR@', 'Å2@V', 'BD@D', 'HER@', 'R@RS', 'LUR@', 'FD@D', 'H5R@')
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
