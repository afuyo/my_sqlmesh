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
  @rename_ehs_to_acord(@mapping_name, @mapping_file),
  is_current
FROM party.ehs_agentno_type2
WHERE
  (
    agenttype = '18'
    AND agentkategori IN ('01', '05')
    AND (
      agentnr = 40646 OR hovedagentnr = 40646
    )
  ) /* Agentur Caval */
  OR (
    agenttype = '19' AND agentkategori IN ('21', '22')
  ) /* Franchise Standard */
  OR (
    agenttype = '19' AND agentkategori IN ('25', '26')
  ) /* Franchise Oslo */
  OR (
    agenttype = '72' AND agentkategori IN ('01', '05')
  ) /* Franchise TM */
