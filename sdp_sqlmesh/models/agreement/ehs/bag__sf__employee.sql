MODEL (
  name agreement.bag__sf__employee,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__person__employee
  ),
  tags hook,
  grain (_pit_hook__person__employee, _hook__person__employee),
  description 'Hook viewpoint of bag__sf__employee data: Generated table for agreement.enr_sf_empjob_usernav',
  column_descriptions (
    employee__businessUnit = 'Generated column for businessUnit',
    employee__company = 'Generated column for company',
    employee__contracttype = 'Generated column for contracttype',
    employee__costcenter = 'Generated column for costcenter',
    employee__countryofcompany = 'Generated column for countryofcompany',
    employee__createddatetime = 'Generated column for createddatetime',
    employee__createdon = 'Generated column for createdon',
    employee__department = 'Generated column for department',
    employee__division = 'Generated column for division',
    employee__lastmodifiedby = 'Generated column for lastmodifiedby',
    employee__lastmodifieddatetime = 'Generated column for lastmodifieddatetime',
    employee__managerid = 'Generated column for managerid',
    employee__tegningsagentur = 'Generated column for tegningsagentur',
    employee__timezone = 'Generated column for timezone',
    employee__usernav_addressline1 = 'Generated column for usernav_addressline1',
    employee__usernav_assignmentuuid = 'Generated column for usernav_assignmentuuid',
    employee__usernav_city = 'Generated column for usernav_city',
    employee__usernav_dateofbirth = 'Generated column for usernav_dateofbirth',
    employee__usernav_defaultfullname = 'Generated column for usernav_defaultfullname',
    employee__usernav_defaultlocale = 'Generated column for usernav_defaultlocale',
    employee__usernav_department = 'Generated column for usernav_department',
    employee__usernav_displayname = 'Generated column for usernav_displayname',
    employee__usernav_division = 'Generated column for usernav_division',
    employee__usernav_email = 'Generated column for usernav_email',
    employee__usernav_empid = 'Generated column for usernav_empid',
    employee__usernav_firstname = 'Generated column for usernav_firstname',
    employee__usernav_futureleader = 'Generated column for usernav_futureleader',
    employee__usernav_gender = 'Generated column for usernav_gender',
    employee__usernav_hiredate = 'Generated column for usernav_hiredate',
    employee__usernav_isprimaryassignment = 'Generated column for usernav_isprimaryassignment',
    employee__usernav_jobcode = 'Generated column for usernav_jobcode',
    employee__usernav_keyposition = 'Generated column for usernav_keyposition',
    employee__usernav_lastmodified = 'Generated column for usernav_lastmodified',
    employee__usernav_lastmodifieddatetime = 'Generated column for usernav_lastmodifieddatetime',
    employee__usernav_lastmodifiedwithtz = 'Generated column for usernav_lastmodifiedwithtz',
    employee__usernav_lastname = 'Generated column for usernav_lastname',
    employee__usernav_location = 'Generated column for usernav_location',
    employee__usernav_loginmethod = 'Generated column for usernav_loginmethod',
    employee__usernav_matrixmanaged = 'Generated column for usernav_matrixmanaged',
    employee__usernav_newtoposition = 'Generated column for usernav_newtoposition',
    employee__usernav_potential = 'Generated column for usernav_potential',
    employee__usernav_scilastmodified = 'Generated column for usernav_scilastmodified',
    employee__usernav_status = 'Generated column for usernav_status',
    employee__usernav_teammemberssize = 'Generated column for usernav_teammemberssize',
    employee__usernav_timezone = 'Generated column for usernav_timezone',
    employee__usernav_title = 'Generated column for usernav_title',
    employee__usernav_totalteamsize = 'Generated column for usernav_totalteamsize',
    employee__usernav_userid = 'Generated column for usernav_userid',
    employee__usernav_username = 'Generated column for usernav_username',
    employee__usernav_zipcode = 'Generated column for usernav_zipcode',
    employee__record_loaded_at = 'Timestamp when this record was loaded into the system',
    employee__record_updated_at = 'Timestamp when this record was last updated',
    employee__record_version = 'Version number for this record',
    employee__record_valid_from = 'Timestamp from which this record version is valid',
    employee__record_valid_to = 'Timestamp until which this record version is valid',
    employee__is_current_record = 'Flag indicating if this is the current valid version of the record',
    _hook__person__employee = 'Reference hook to person hook',
    _hook__person__seller = 'Reference hook to person hook',
    _pit_hook__person__employee = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    businessUnit AS employee__businessUnit,
    company AS employee__company,
    contracttype AS employee__contracttype,
    costcenter AS employee__costcenter,
    countryofcompany AS employee__countryofcompany,
    createddatetime AS employee__createddatetime,
    createdon AS employee__createdon,
    department AS employee__department,
    division AS employee__division,
    lastmodifiedby AS employee__lastmodifiedby,
    lastmodifieddatetime AS employee__lastmodifieddatetime,
    managerid AS employee__managerid,
    tegningsagentur AS employee__tegningsagentur,
    timezone AS employee__timezone,
    usernav_addressline1 AS employee__usernav_addressline1,
    usernav_assignmentuuid AS employee__usernav_assignmentuuid,
    usernav_city AS employee__usernav_city,
    usernav_dateofbirth AS employee__usernav_dateofbirth,
    usernav_defaultfullname AS employee__usernav_defaultfullname,
    usernav_defaultlocale AS employee__usernav_defaultlocale,
    usernav_department AS employee__usernav_department,
    usernav_displayname AS employee__usernav_displayname,
    usernav_division AS employee__usernav_division,
    usernav_email AS employee__usernav_email,
    usernav_empid AS employee__usernav_empid,
    usernav_firstname AS employee__usernav_firstname,
    usernav_futureleader AS employee__usernav_futureleader,
    usernav_gender AS employee__usernav_gender,
    usernav_hiredate AS employee__usernav_hiredate,
    usernav_isprimaryassignment AS employee__usernav_isprimaryassignment,
    usernav_jobcode AS employee__usernav_jobcode,
    usernav_keyposition AS employee__usernav_keyposition,
    usernav_lastmodified AS employee__usernav_lastmodified,
    usernav_lastmodifieddatetime AS employee__usernav_lastmodifieddatetime,
    usernav_lastmodifiedwithtz AS employee__usernav_lastmodifiedwithtz,
    usernav_lastname AS employee__usernav_lastname,
    usernav_location AS employee__usernav_location,
    usernav_loginmethod AS employee__usernav_loginmethod,
    usernav_matrixmanaged AS employee__usernav_matrixmanaged,
    usernav_newtoposition AS employee__usernav_newtoposition,
    usernav_potential AS employee__usernav_potential,
    usernav_scilastmodified AS employee__usernav_scilastmodified,
    usernav_status AS employee__usernav_status,
    usernav_teammemberssize AS employee__usernav_teammemberssize,
    usernav_timezone AS employee__usernav_timezone,
    usernav_title AS employee__usernav_title,
    usernav_totalteamsize AS employee__usernav_totalteamsize,
    usernav_userid AS employee__usernav_userid,
    usernav_username AS employee__usernav_username,
    usernav_zipcode AS employee__usernav_zipcode,
    FROM_ISO8601_TIMESTAMP(usernav_lastmodified) AS employee__modified_date, /* modified_date AS employee__modified_date, */
    ROW_NUMBER() OVER (PARTITION BY usernav_username ORDER BY FROM_ISO8601_TIMESTAMP(usernav_lastmodified)::TIMESTAMP(6)) AS employee__record_version,
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS employee__record_loaded_at
  FROM agreement.enr_sf_empjob_usernav
), _validity AS (
  SELECT
    *,
    CASE
      WHEN employee__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE employee__record_loaded_at
    END AS employee__record_valid_from, /* ROW_NUMBER() OVER (PARTITION BY employee__usernav_username ORDER BY employee__record_loaded_at) AS employee__record_version, */
    COALESCE(
      LEAD(employee__record_loaded_at) OVER (PARTITION BY employee__usernav_username ORDER BY employee__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS employee__record_valid_to
  /* employee__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS employee__is_current_record, */ /* CASE */ /* WHEN employee__is_current_record */ /* THEN employee__record_loaded_at */ /* ELSE employee__record_valid_to */ /* END AS employee__record_updated_at */
  FROM staging
), validity AS (
  SELECT
    *,
    employee__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS employee__is_current_record,
    CASE
      WHEN employee__is_current_record
      THEN employee__record_loaded_at
      ELSE employee__record_valid_to
    END AS employee__record_updated_at
  FROM _validity
), hooks AS (
  SELECT
    CONCAT('person__employee__sf|', employee__usernav_username) AS _hook__person__employee,
    CONCAT('person__seller__sf|', employee__usernav_username) AS _hook__person__seller,
    CONCAT_WS(
      '~',
      _hook__person__employee,
      'epoch__valid_from|' || employee__record_valid_from::VARCHAR
    ) AS _pit_hook__person__employee,
        CONCAT_WS(
      '~',
      _hook__person__seller,
      'epoch__valid_from|' || employee__record_valid_from::VARCHAR
    ) AS _pit_hook__person__seller,
    *
  FROM validity
)
SELECT
  _pit_hook__person__employee::VARBINARY,
  _hook__person__employee::VARBINARY,
  _pit_hook__person__seller::VARBINARY,
  _hook__person__seller::VARBINARY,
  employee__businessUnit::VARCHAR,
  employee__company::VARCHAR,
  employee__contracttype::VARCHAR,
  employee__costcenter::VARCHAR,
  employee__countryofcompany::VARCHAR,
  employee__createddatetime::VARCHAR,
  employee__createdon::VARCHAR,
  employee__department::VARCHAR,
  employee__division::VARCHAR,
  employee__lastmodifiedby::VARCHAR,
  employee__lastmodifieddatetime::VARCHAR,
  employee__managerid::VARCHAR,
  employee__tegningsagentur::VARCHAR,
  employee__timezone::VARCHAR,
  employee__usernav_addressline1::VARCHAR,
  employee__usernav_assignmentuuid::VARCHAR,
  employee__usernav_city::VARCHAR,
  employee__usernav_dateofbirth::VARCHAR,
  employee__usernav_defaultfullname::VARCHAR,
  employee__usernav_defaultlocale::VARCHAR,
  employee__usernav_department::VARCHAR,
  employee__usernav_displayname::VARCHAR,
  employee__usernav_division::VARCHAR,
  employee__usernav_email::VARCHAR,
  employee__usernav_empid::VARCHAR,
  employee__usernav_firstname::VARCHAR,
  employee__usernav_futureleader::VARCHAR,
  employee__usernav_gender::VARCHAR,
  employee__usernav_hiredate::VARCHAR,
  employee__usernav_isprimaryassignment::VARCHAR,
  employee__usernav_jobcode::VARCHAR,
  employee__usernav_keyposition::VARCHAR,
  employee__usernav_lastmodified::VARCHAR,
  employee__usernav_lastmodifieddatetime::VARCHAR,
  employee__usernav_lastmodifiedwithtz::VARCHAR,
  employee__usernav_lastname::VARCHAR,
  employee__usernav_location::VARCHAR,
  employee__usernav_loginmethod::VARCHAR,
  employee__usernav_matrixmanaged::VARCHAR,
  employee__usernav_newtoposition::VARCHAR,
  employee__usernav_potential::VARCHAR,
  employee__usernav_scilastmodified::VARCHAR,
  employee__usernav_status::VARCHAR,
  employee__usernav_teammemberssize::VARCHAR,
  employee__usernav_timezone::VARCHAR,
  employee__usernav_title::VARCHAR,
  employee__usernav_totalteamsize::VARCHAR,
  employee__usernav_userid::VARCHAR,
  employee__usernav_username::VARCHAR,
  employee__usernav_zipcode::VARCHAR,
  employee__modified_date::TIMESTAMP(6),
  employee__record_loaded_at::TIMESTAMP,
  employee__record_updated_at::TIMESTAMP(6),
  employee__record_version::VARCHAR,
  employee__record_valid_from::TIMESTAMP,
  employee__record_valid_to::TIMESTAMP,
  employee__is_current_record::BOOLEAN
FROM hooks
WHERE
  1 = 1 AND employee__record_updated_at BETWEEN @start_dt AND @end_dt
