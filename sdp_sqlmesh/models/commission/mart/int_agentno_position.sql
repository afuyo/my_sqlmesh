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
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    MD5(
      CONCAT(
        COALESCE(party_identifier::VARCHAR, ''),
        COALESCE(partyrolerelationshipstatus_reason::VARCHAR, ''),
        COALESCE(productgroup_lineofbusiness::VARCHAR, ''),
        COALESCE(manager_party_identifier::VARCHAR, ''),
        COALESCE(employmentrelationship_effectiveperiodstart::VARCHAR, ''),
        COALESCE(employmentrelationship_effectiveperiodend::VARCHAR, '')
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
    groupmember_roleplayerperiodstart,
    accessregistration_username,
    manager_party_identifier,
    id,
    employmentrelationship_effectiveperiodstart,
    employmentrelationship_effectiveperiodend,
    is_current_rn,
    ROW_NUMBER() OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart ASC) AS is_fist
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
    CASE
      WHEN is_fist = 1
      THEN employmentrelationship_effectiveperiodstart
      ELSE FORMAT_DATETIME(DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'), 'yyyy-MM-dd HH:mm:ss.SSS')::VARCHAR
    END AS groupmember_roleplayerperiodstart,
    LEAD(
      FORMAT_DATETIME(DATE_PARSE(groupmember_roleplayerperiodstart, '%y%m%d'), 'yyyy-MM-dd HH:mm:ss.SSS')::VARCHAR
    ) OVER (PARTITION BY party_identifier ORDER BY groupmember_roleplayerperiodstart) AS groupmember_roleplayerperiodend,
    CASE WHEN is_current_rn = 1 THEN 1 ELSE 0 END AS is_current,
    id
  FROM agent_pre_final
)
SELECT
  CASE
    WHEN productgroup_lineofbusiness = '18' AND (
      rolecategory_name IN ('01', '05')
    )
    THEN CONCAT('AGENTUR-CAVAL-', TO_BASE(party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '19' AND (
      rolecategory_name IN ('21', '22')
    )
    THEN CONCAT('FRANCHISE-STANDARD-', TO_BASE(party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '19' AND (
      rolecategory_name IN ('25', '26')
    )
    THEN CONCAT('FRANCHISE-OSLO-', TO_BASE(party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '72' AND (
      rolecategory_name IN ('01', '05')
    )
    THEN CONCAT('FRANCHISE-TM-', TO_BASE(party_identifier * 78, 16)::VARCHAR)
    ELSE NULL
  END AS position_name,
  CASE
    WHEN productgroup_lineofbusiness = '18' AND (
      rolecategory_name IN ('01', '05')
    )
    THEN CONCAT('AGENTUR-CAVAL-', TO_BASE(manager_party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '19' AND (
      rolecategory_name IN ('21', '22')
    )
    THEN CONCAT('FRANCHISE-STANDARD-', TO_BASE(manager_party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '19' AND (
      rolecategory_name IN ('25', '26')
    )
    THEN CONCAT('FRANCHISE-OSLO-', TO_BASE(manager_party_identifier * 78, 16)::VARCHAR)
    WHEN productgroup_lineofbusiness = '72' AND (
      rolecategory_name IN ('01', '05')
    )
    THEN CONCAT('FRANCHISE-TM-', TO_BASE(manager_party_identifier * 78, 16)::VARCHAR)
    ELSE NULL
  END AS manager_position_name,
  CASE
    WHEN productgroup_lineofbusiness = '18' AND rolecategory_name = '01'
    THEN 'Caval Agent'
    WHEN productgroup_lineofbusiness = '18' AND rolecategory_name = '05'
    THEN 'Caval Forsikring'
    WHEN productgroup_lineofbusiness = '19' AND rolecategory_name = '21'
    THEN 'Franchise Standard Agent'
    WHEN productgroup_lineofbusiness = '19' AND rolecategory_name = '22'
    THEN 'Franchise Standard'
    WHEN productgroup_lineofbusiness = '19' AND rolecategory_name = '25'
    THEN 'Franchise Oslo Agent'
    WHEN productgroup_lineofbusiness = '19' AND rolecategory_name = '26'
    THEN 'Franchise Oslo'
    WHEN productgroup_lineofbusiness = '72' AND rolecategory_name = '01'
    THEN 'Franchise TM Agent'
    WHEN productgroup_lineofbusiness = '72' AND rolecategory_name = '05'
    THEN 'Franchise TM'
    ELSE NULL
  END AS title_name,
  FORMAT_DATETIME(groupmember_roleplayerperiodstart::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR AS creditstartdate,
  CASE
    WHEN partyrolerelationshipstatus_reason = '2'
    THEN FORMAT_DATETIME(DATE_ADD('MONTH', 1, groupmember_roleplayerperiodstart::TIMESTAMP), 'yyyy-MM-dd')::VARCHAR || 'T00:00:00.000'
    ELSE COALESCE(
      FORMAT_DATETIME(groupmember_roleplayerperiodend::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR,
      '2200-01-01T00:00:00.000'
    )
  END AS creditend,
  FORMAT_DATETIME(groupmember_roleplayerperiodstart::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR AS processingstartdate,
  CASE
    WHEN partyrolerelationshipstatus_reason = '2'
    THEN FORMAT_DATETIME(DATE_ADD('MONTH', 1, groupmember_roleplayerperiodstart::TIMESTAMP), 'yyyy-MM-dd')::VARCHAR || 'T00:00:00.000'
    ELSE COALESCE(
      FORMAT_DATETIME(groupmember_roleplayerperiodend::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR,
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
  FORMAT_DATETIME(groupmember_roleplayerperiodstart::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR AS groupmember_roleplayerperiodstart,
  COALESCE(
    FORMAT_DATETIME(groupmember_roleplayerperiodend::TIMESTAMP, 'yyyy-MM-dd''T''HH:mm:ss.SSS')::VARCHAR,
    '2200-01-01T00:00:00.000'
  ) AS groupmember_roleplayerperiodend,
  is_current
FROM agent_final
where employmentrelationship_effectiveperiodend>='2025-01-01T00:00:00.000'
