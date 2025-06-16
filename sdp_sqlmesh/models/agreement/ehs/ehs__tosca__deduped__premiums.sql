MODEL (
  name agreement.ehs__tosca__deduped__premiums,
  kind VIEW
);

WITH union_deduped_policies AS (
  SELECT
    *
  FROM agreement.ehs__tosca__deduped__poli
  UNION ALL
  SELECT
    *
  FROM agreement.ehs__tosca__deduped__prep
)
SELECT
  *,
  CASE
    WHEN insuranceagreement_typename IN ('POLICY', 'POLICY_H')
    THEN 'POLI'
    ELSE 'PREP'
  END AS systemid
FROM union_deduped_policies
