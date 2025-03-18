MODEL (
  name sales_dk.int_productagreement_dk,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

@DEF(mapping_name, ehs_tosca_policy_to_int_productagreement_dk);

WITH base AS (
  SELECT
    @rename_ehs_to_acord(@mapping_name)
  FROM agreement.ehs_tosca_policy1
  WHERE
    forsident = '6055003903894'
), final AS (
  SELECT
    *
  FROM base
)
SELECT
  *
FROM final
