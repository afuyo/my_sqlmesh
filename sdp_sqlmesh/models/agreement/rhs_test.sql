MODEL (
  name agreement.rhs_test,
  kind FULL
);

WITH base AS (
  SELECT
    a.ab AS left_aktivitetnr,
    SUBSTRING(a.ag, 1, 4) AS aktivitetdato_aar
  FROM sdp.agreement.rhs_f028 AS a
  WHERE
    1 = 1 AND SUBSTRING(ag, 1, 4) IN ('2025', '2024') AND af = 'BEDA'
), "right" AS (
  SELECT
    aktivitetnr AS right_aktivitetnr
  FROM sdp.agreement.ehs__tosca__deduped__sagstyrakt
  WHERE
    aktivitettype = 'BEDA'
)
SELECT
  left_aktivitetnr,
  aktivitetdato_aar,
  right_aktivitetnr
FROM base
LEFT JOIN "right"
  ON base.left_aktivitetnr = "right".right_aktivitetnr
WHERE
  right_aktivitetnr IS NULL
