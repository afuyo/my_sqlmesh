MODEL (
  name commission.int_agentno,
  kind VIEW,
  start '2021-01-01',
  cron '@daily',
  audits (
    NOT_NULL_NON_BLOCKING(
      columns := (
        party_fullname,
        partyrolerelationshipstatus_reason,
        productgroup_lineofbusiness,
        manager_party_identifier
      )
    )
  )
);

@DEF(mapping_name, ehs_agentno_type2_to_int_agentno);

@DEF(mapping_file, "sdp_sqlmesh/models/commission/pms_agentno.yaml");

SELECT
  @rename_ehs_to_acord(@mapping_name, @mapping_file)
FROM party.ehs_agentno_type2
