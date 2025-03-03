MODEL (
  name sales.int_productagreement_dk,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

@DEF(source_name, ehs_tosca_policy);

WITH base AS (
  SELECT
    @rename_ehs_to_acord(@source_name)
  FROM agreement.ehs_tosca_policy
), final AS (
  SELECT
    *
  FROM base
)
SELECT
  *
FROM final
