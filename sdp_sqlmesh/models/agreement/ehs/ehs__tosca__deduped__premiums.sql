MODEL (
  name agreement.ehs__tosca__deduped__premiums,
  kind VIEW
);

WITH union_deduped_policies AS (
  SELECT
    *
  FROM agreement.ehs__tosca__deduped__policy
  UNION ALL
  SELECT
    *
  FROM agreement.ehs__tosca__deduped__prepolicy
)
SELECT
  *
FROM union_deduped_policies
