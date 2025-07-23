MODEL (
  name commission.int_agent_dk,
  kind VIEW,
  cron '@daily'
);

@DEF(mapping_name, int_agent_dk);

@DEF(mapping_file, "sdp_sqlmesh/models/commission/tryg_agent_dk.yaml");

SELECT
  @rename_ehs_to_acord(@mapping_name, @mapping_file)
FROM party.ehs_custbetjeneruser_dk
WHERE
  1 = 1
