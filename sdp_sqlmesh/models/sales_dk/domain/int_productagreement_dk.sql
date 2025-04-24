MODEL (
  name sales_dk.int_productagreement_dk,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

@DEF(mapping_name, ehs_tosca_policy_to_int_productagreement_dk);

@DEF(mapping_file, "sdp_sqlmesh/tosca_sales_productagreement.yaml");

WITH base AS (
  SELECT
    @rename_ehs_to_acord(@mapping_name, @mapping_file)
  /* FROM agreement.ehs_tosca_policy1 */
  FROM agreement.ehs__tosca__deduped__premiums
  WHERE
    1 = 1
), final AS (
  SELECT
    *
  FROM base
)
SELECT
  *
FROM final
