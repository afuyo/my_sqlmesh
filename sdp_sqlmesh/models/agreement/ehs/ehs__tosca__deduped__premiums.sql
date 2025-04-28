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
  *
FROM union_deduped_policies
