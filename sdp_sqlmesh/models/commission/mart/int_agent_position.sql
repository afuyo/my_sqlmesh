MODEL (
  name commission.int_agentno_position,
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
    MD5(
      CONCAT(
        COALESCE(party_identifier::VARCHAR, ''),
        COALESCE(partyrolerelationshipstatus_reason::VARCHAR, ''),
        COALESCE(productgroup_lineofbusiness::VARCHAR, ''),
        COALESCE(manager_party_identifier::VARCHAR, '')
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
    id,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY groupmember_roleplayerperiodstart ASC) AS rn
  FROM base
), updated_agents_shaped AS (
  SELECT
    *,
    '1970-01-01 00:00:00.000' AS employmentrelationship_effectiveperiodstart, /* -dummy values 1970-01-01 hire date, 2050-01-01 termination date */
    CASE
      WHEN partyrolerelationshipstatus_reason = '2'
      THEN FORMAT_DATETIME(DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'), 'yyyy-MM-dd HH:mm:ss.SSS')::VARCHAR
      ELSE '2200-01-01 00:00:00.000'
    END AS employmentrelationship_effectiveperiodend,
    ROW_NUMBER() OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart DESC) AS is_current_rn
  FROM updated_agents
  WHERE
    rn = 1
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
    groupmember_roleplayerperiodstart,
    LEAD(groupmember_roleplayerperiodstart) OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart) AS groupmember_roleplayerperiodend,
    CASE WHEN is_current_rn = 1 THEN 1 ELSE 0 END AS is_current,
    id
  FROM updated_agents_shaped
)
SELECT
  CASE
    WHEN party_identifier = 40646 OR manager_party_identifier = 40646
    THEN CONCAT('AGENTUR-CAVAL-', TO_BASE(party_identifier * 78, 16)::VARCHAR)
    ELSE NULL
  END AS position_name,
  CASE
    WHEN manager_party_identifier = 40646
    THEN CONCAT('AGENTUR-CAVAL-', TO_BASE(manager_party_identifier * 78, 16)::VARCHAR)
    ELSE NULL
  END AS manager_position_name,
  CASE
    WHEN manager_party_identifier = 40646
    THEN 'Caval Agent'
    WHEN party_identifier = 40646
    THEN 'Caval Forsikring'
    ELSE NULL
  END AS title_name,
  FORMAT_DATETIME(
    DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'),
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS creditstartdate,
  CASE
    WHEN partyrolerelationshipstatus_reason = '2'
    THEN FORMAT_DATETIME(
      DATE_ADD('MONTH', 1, employmentrelationship_effectiveperiodend::TIMESTAMP),
      'yyyy-MM'
    )::VARCHAR || '-23T00:00:00.000'
    ELSE COALESCE(
      FORMAT_DATETIME(
        DATE_PARSE(groupmember_roleplayerperiodend, '%y%m%d'),
        'yyyy-MM-dd''T''HH:mm:ss.SSS'
      )::VARCHAR,
      '2200-01-01T00:00:00.000'
    )
  END AS creditend,
  FORMAT_DATETIME(
    DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'),
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS processingstartdate,
  CASE
    WHEN partyrolerelationshipstatus_reason = '2'
    THEN FORMAT_DATETIME(
      DATE_ADD('MONTH', 1, employmentrelationship_effectiveperiodend::TIMESTAMP),
      'yyyy-MM'
    )::VARCHAR || '-23T00:00:00.000'
    ELSE COALESCE(
      FORMAT_DATETIME(
        DATE_PARSE(groupmember_roleplayerperiodend, '%y%m%d'),
        'yyyy-MM-dd''T''HH:mm:ss.SSS'
      )::VARCHAR,
      '2200-01-01T00:00:00.000'
    )
  END AS processingenddate,
  party_identifier,
  partyrolerelationshipstatus_reason,
  party_fullname,
  productgroup_lineofbusiness,
  rolecategory_name,
  accessregistration_username,
  manager_party_identifier,
  FORMAT_DATETIME(
    employmentrelationship_effectiveperiodstart::TIMESTAMP,
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS employmentrelationship_effectiveperiodstart,
  FORMAT_DATETIME(
    employmentrelationship_effectiveperiodend::TIMESTAMP,
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS employmentrelationship_effectiveperiodend,
  FORMAT_DATETIME(
    DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'),
    'yyyy-MM-dd''T''HH:mm:ss.SSS'
  )::VARCHAR AS groupmember_roleplayerperiodstart,
  COALESCE(
    FORMAT_DATETIME(
      DATE_PARSE(groupmember_roleplayerperiodend, '%y%m%d'),
      'yyyy-MM-dd''T''HH:mm:ss.SSS'
    )::VARCHAR,
    '2200-01-01T00:00:00.000'
  ) AS groupmember_roleplayerperiodend,
  is_current
FROM agent_final
