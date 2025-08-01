MODEL (
  name commission.int_agentno_participant,
  kind VIEW,
  start '2021-01-01',
  cron '@daily',
  audits (
    UNIQUE_COMBINATION_OF_COLUMNS_NON_BLOCKING(columns := (party_identifier, groupmember_roleplayerperiodstart))
  )
);

WITH base AS (
  SELECT
    party_identifier,
    partyrolerelationshipstatus_reason,
    party_fullname,
    productgroup_lineofbusiness,
    rolecategory_name,
    groupmember_roleplayerperiodstart,
    accessregistration_username,
    manager_party_identifier,
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    txemailaddress_identifier,
    MD5(
      CONCAT(
        COALESCE(party_identifier::VARCHAR, ''),
        COALESCE(partyrolerelationshipstatus_reason::VARCHAR, ''),
        COALESCE(party_fullname::VARCHAR, ''),
        COALESCE(accessregistration_username::VARCHAR, ''),
        COALESCE(employmentrelationship_effectiveperiodstart::VARCHAR, ''),
        COALESCE(employmentrelationship_effectiveperiodend::VARCHAR, ''),
        COALESCE(txemailaddress_identifier::VARCHAR, '')
      )::VARBINARY
    ) AS ID
  FROM sdp.commission.int_agentno
), updated_agents AS (
  SELECT
    party_identifier,
    partyrolerelationshipstatus_reason,
    party_fullname,
    productgroup_lineofbusiness,
    rolecategory_name,
    groupmember_roleplayerperiodstart,
    accessregistration_username,
    manager_party_identifier,
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    txemailaddress_identifier,
    id,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY groupmember_roleplayerperiodstart ASC) AS rn
  FROM base
), updated_agents_shaped AS (
  SELECT
    party_identifier,
    partyrolerelationshipstatus_reason,
    party_fullname,
    productgroup_lineofbusiness,
    rolecategory_name,
    groupmember_roleplayerperiodstart,
    accessregistration_username,
    manager_party_identifier,
    txemailaddress_identifier,
    id,
    CASE
      WHEN employmentrelationship_effectiveperiodstart = '000000'
      THEN '1970-01-01 00:00:00.000'
      ELSE FORMAT_DATETIME(
        DATE_PARSE(employmentrelationship_effectiveperiodstart, '%y%m%d'),
        'yyyy-MM-dd HH:mm:ss.SSS'
      )::VARCHAR
    END AS employmentrelationship_effectiveperiodstart,
    CASE
      WHEN employmentrelationship_effectiveperiodend IN ('000000', '')
      THEN '2200-01-01 00:00:00.000'
      ELSE FORMAT_DATETIME(
        DATE_PARSE(employmentrelationship_effectiveperiodend, '%y%m%d'),
        'yyyy-MM-dd HH:mm:ss.SSS'
      )::VARCHAR
    END AS employmentrelationship_effectiveperiodend,
    ROW_NUMBER() OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart DESC) AS is_current_rn
  FROM updated_agents
  WHERE
    rn = 1
), agent_pre_final AS (
  SELECT
    party_identifier,
    partyrolerelationshipstatus_reason,
    party_fullname,
    productgroup_lineofbusiness,
    rolecategory_name,
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    accessregistration_username,
    manager_party_identifier,
    txemailaddress_identifier,
    groupmember_roleplayerperiodstart,
    LEAD(groupmember_roleplayerperiodstart) OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart) AS groupmember_roleplayerperiodend,
    CASE WHEN is_current_rn = 1 THEN 1 ELSE 0 END AS is_current,
    ROW_NUMBER() OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart ASC) AS is_first,
    id
  FROM updated_agents_shaped
), agent_final AS (
  SELECT
    party_identifier,
    partyrolerelationshipstatus_reason,
    party_fullname,
    productgroup_lineofbusiness,
    rolecategory_name,
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    accessregistration_username,
    manager_party_identifier,
    txemailaddress_identifier,
    CASE
      WHEN is_first = 1
      THEN employmentrelationship_effectiveperiodstart
      ELSE FORMAT_DATETIME(DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'), 'yyyy-MM-dd HH:mm:ss.SSS')::VARCHAR
    END AS groupmember_roleplayerperiodstart,
    FORMAT_DATETIME(DATE_PARSE(groupmember_roleplayerperiodend, '%y%m%d'), 'yyyy-MM-dd HH:mm:ss.SSS')::VARCHAR AS groupmember_roleplayerperiodend,
    is_current
  FROM agent_pre_final
)
SELECT
  party_identifier,
  partyrolerelationshipstatus_reason,
  party_fullname,
  productgroup_lineofbusiness,
  rolecategory_name,
  accessregistration_username,
  manager_party_identifier,
  txemailaddress_identifier,
  FORMAT_DATETIME(
    employmentrelationship_effectiveperiodstart::TIMESTAMP,
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS employmentrelationship_effectiveperiodstart,
  FORMAT_DATETIME(
    employmentrelationship_effectiveperiodend::TIMESTAMP,
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS employmentrelationship_effectiveperiodend,
  FORMAT_DATETIME(groupmember_roleplayerperiodstart::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR AS groupmember_roleplayerperiodstart,
  COALESCE(
    FORMAT_DATETIME(groupmember_roleplayerperiodend::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR,
    '2200-01-01T00:00:00.000'
  ) AS groupmember_roleplayerperiodend,
  is_current
FROM agent_final
WHERE
  employmentrelationship_effectiveperiodend >= '2025-01-01T00:00:00.000'
