MODEL (
  name agreement.ehs__sf__deduped__empjob_usernav,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _hook__person__employee
  ),
  description 'Dedupe assumption: Some of the records in the source have very similar kakfa timestamps and Trino is not able to handle that.
That is why for time being we only take the most recent record for each usernav_username. This is a temporary solution until we find a better way to handle this.
Below two different kafka timestamps will result in the same Trino timestamp(6) which will create duplicates further downstreamn in bridges and events tables,
where we use timestamp as part of the _pit_hooks.

T01ASIS	1733759413141	2024-12-09 16:50:13.100 +0100
T01ASIS	1733759413144	2024-12-09 16:50:13.100 +0100'
);

WITH base AS (
  SELECT
    CONCAT('person__employee__sf|', usernav_username) AS _hook__person__employee,
    businessunit,
    company,
    contracttype,
    costcenter,
    countryofcompany,
    createddatetime,
    createdon,
    department,
    division,
    lastmodifiedby,
    lastmodifieddatetime,
    managerid,
    tegningsagentur,
    bagentur,
    timezone,
    emplstatus,
    customstring37,
    usernav_addressline1,
    usernav_assignmentuuid,
    usernav_city,
    usernav_dateofbirth,
    usernav_defaultfullname,
    usernav_defaultlocale,
    usernav_department,
    usernav_displayname,
    usernav_division,
    usernav_email,
    usernav_empid,
    usernav_firstname,
    usernav_futureleader,
    usernav_gender,
    usernav_hiredate,
    usernav_isprimaryassignment,
    usernav_jobcode,
    usernav_keyposition,
    usernav_lastmodified,
    usernav_lastmodifieddatetime,
    usernav_lastmodifiedwithtz,
    usernav_lastname,
    usernav_location,
    usernav_loginmethod,
    usernav_matrixmanaged,
    usernav_newtoposition,
    usernav_potential,
    usernav_scilastmodified,
    usernav_status,
    usernav_teammemberssize,
    usernav_timezone,
    usernav_title,
    usernav_totalteamsize,
    usernav_userid,
    usernav_username,
    usernav_zipcode,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic
  FROM agreement.enr_sf_empjob_usernav
  WHERE
    1 = 1
), dedup AS (
  SELECT
    *
  FROM base AS dedup_sub
  WHERE
    1 = 1
    AND DATE_TRUNC('SECOND', FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6)) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
    AND kafka_offset = (
      SELECT
        MAX(kafka_offset)
      FROM agreement.enr_sf_empjob_usernav AS dedup_at
      WHERE
        1 = 1
        AND DATE_TRUNC('SECOND', FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6)) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
        AND dedup_sub.usernav_username = dedup_at.usernav_username
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(agreement.enr_sf_empjob_usernav) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
  WHERE
    1 = 1
)
SELECT
  _hook__person__employee::VARBINARY,
  businessunit::VARCHAR,
  company::VARCHAR,
  contracttype::VARCHAR,
  costcenter::VARCHAR,
  countryofcompany::VARCHAR,
  createddatetime::VARCHAR,
  createdon::VARCHAR,
  department::VARCHAR,
  division::VARCHAR,
  lastmodifiedby::VARCHAR,
  lastmodifieddatetime::VARCHAR,
  managerid::VARCHAR,
  tegningsagentur::VARCHAR,
  bagentur::VARCHAR,
  timezone::VARCHAR,
  emplstatus::VARCHAR,
  customstring37::VARCHAR,
  usernav_addressline1::VARCHAR,
  usernav_assignmentuuid::VARCHAR,
  usernav_city::VARCHAR,
  usernav_dateofbirth::VARCHAR,
  usernav_defaultfullname::VARCHAR,
  usernav_defaultlocale::VARCHAR,
  usernav_department::VARCHAR,
  usernav_displayname::VARCHAR,
  usernav_division::VARCHAR,
  usernav_email::VARCHAR,
  usernav_empid::VARCHAR,
  usernav_firstname::VARCHAR,
  usernav_futureleader::VARCHAR,
  usernav_gender::VARCHAR,
  usernav_hiredate::VARCHAR,
  usernav_isprimaryassignment::VARCHAR,
  usernav_jobcode::VARCHAR,
  usernav_keyposition::VARCHAR,
  usernav_lastmodified::VARCHAR,
  usernav_lastmodifieddatetime::VARCHAR,
  usernav_lastmodifiedwithtz::VARCHAR,
  usernav_lastname::VARCHAR,
  usernav_location::VARCHAR,
  usernav_loginmethod::VARCHAR,
  usernav_matrixmanaged::VARCHAR,
  usernav_newtoposition::VARCHAR,
  usernav_potential::VARCHAR,
  usernav_scilastmodified::VARCHAR,
  usernav_status::VARCHAR,
  usernav_teammemberssize::VARCHAR,
  usernav_timezone::VARCHAR,
  usernav_title::VARCHAR,
  usernav_totalteamsize::VARCHAR,
  usernav_userid::VARCHAR,
  usernav_username::VARCHAR,
  usernav_zipcode::VARCHAR,
  kafka_key::VARCHAR,
  kafka_offset::BIGINT,
  kafka_partition::INTEGER,
  kafka_timestamp::BIGINT,
  kafka_topic::VARCHAR,
  invocation_id::VARCHAR,
  invocation_ts::TIMESTAMP(6)
FROM final
WHERE
  1 = 1
  AND DATE_TRUNC('SECOND', FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6)) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
