MODEL (
  name agreement.bag__sf__sales_person,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key __pit_hook__person__sales_person
  ),
  tags hook,
  start '2021-01-01',
  cron '@daily',
  grain (__pit_hook__person__sales_person, __hook__person__sales_person),
  description 'Hook viewpoint of bag__sf__ehs_sales_person data: Generated table for agreement.enr_sf_empjob_usernav',
  column_descriptions (
    sales_person__businessUnit = 'Generated column for businessUnit',
    sales_person__company = 'Generated column for company',
    sales_person__contracttype = 'Generated column for contracttype',
    sales_person__costcenter = 'Generated column for costcenter',
    sales_person__countryofcompany = 'Generated column for countryofcompany',
    sales_person__createddatetime = 'Generated column for createddatetime',
    sales_person__createdon = 'Generated column for createdon',
    sales_person__department = 'Generated column for department',
    sales_person__division = 'Generated column for division',
    sales_person__lastmodifiedby = 'Generated column for lastmodifiedby',
    sales_person__lastmodifieddatetime = 'Generated column for lastmodifieddatetime',
    sales_person__managerid = 'Generated column for managerid',
    sales_person__tegningsagentur = 'Generated column for tegningsagentur',
    sales_person__timezone = 'Generated column for timezone',
    sales_person__usernav_addressline1 = 'Generated column for usernav_addressline1',
    sales_person__usernav_assignmentuuid = 'Generated column for usernav_assignmentuuid',
    sales_person__usernav_city = 'Generated column for usernav_city',
    sales_person__usernav_dateofbirth = 'Generated column for usernav_dateofbirth',
    sales_person__usernav_defaultfullname = 'Generated column for usernav_defaultfullname',
    sales_person__usernav_defaultlocale = 'Generated column for usernav_defaultlocale',
    sales_person__usernav_department = 'Generated column for usernav_department',
    sales_person__usernav_displayname = 'Generated column for usernav_displayname',
    sales_person__usernav_division = 'Generated column for usernav_division',
    sales_person__usernav_email = 'Generated column for usernav_email',
    sales_person__usernav_empid = 'Generated column for usernav_empid',
    sales_person__usernav_firstname = 'Generated column for usernav_firstname',
    sales_person__usernav_futureleader = 'Generated column for usernav_futureleader',
    sales_person__usernav_gender = 'Generated column for usernav_gender',
    sales_person__usernav_hiredate = 'Generated column for usernav_hiredate',
    sales_person__usernav_isprimaryassignment = 'Generated column for usernav_isprimaryassignment',
    sales_person__usernav_jobcode = 'Generated column for usernav_jobcode',
    sales_person__usernav_keyposition = 'Generated column for usernav_keyposition',
    sales_person__usernav_lastmodified = 'Generated column for usernav_lastmodified',
    sales_person__usernav_lastmodifieddatetime = 'Generated column for usernav_lastmodifieddatetime',
    sales_person__usernav_lastmodifiedwithtz = 'Generated column for usernav_lastmodifiedwithtz',
    sales_person__usernav_lastname = 'Generated column for usernav_lastname',
    sales_person__usernav_location = 'Generated column for usernav_location',
    sales_person__usernav_loginmethod = 'Generated column for usernav_loginmethod',
    sales_person__usernav_matrixmanaged = 'Generated column for usernav_matrixmanaged',
    sales_person__usernav_newtoposition = 'Generated column for usernav_newtoposition',
    sales_person__usernav_potential = 'Generated column for usernav_potential',
    sales_person__usernav_scilastmodified = 'Generated column for usernav_scilastmodified',
    sales_person__usernav_status = 'Generated column for usernav_status',
    sales_person__usernav_teammemberssize = 'Generated column for usernav_teammemberssize',
    sales_person__usernav_timezone = 'Generated column for usernav_timezone',
    sales_person__usernav_title = 'Generated column for usernav_title',
    sales_person__usernav_totalteamsize = 'Generated column for usernav_totalteamsize',
    sales_person__usernav_userid = 'Generated column for usernav_userid',
    sales_person__usernav_username = 'Generated column for usernav_username',
    sales_person__usernav_zipcode = 'Generated column for usernav_zipcode',
    sales_person__record_loaded_at = 'Timestamp when this record was loaded into the system',
    sales_person__record_updated_at = 'Timestamp when this record was last updated',
    sales_person__record_version = 'Version number for this record',
    sales_person__record_valid_from = 'Timestamp from which this record version is valid',
    sales_person__record_valid_to = 'Timestamp until which this record version is valid',
    sales_person__is_current_record = 'Flag indicating if this is the current valid version of the record',
    __hook__person__sales_person = 'Reference hook to person hook',
    __pit_hook__person__sales_person = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    businessUnit AS sales_person__businessUnit,
    company AS sales_person__company,
    contracttype AS sales_person__contracttype,
    costcenter AS sales_person__costcenter,
    countryofcompany AS sales_person__countryofcompany,
    createddatetime AS sales_person__createddatetime,
    createdon AS sales_person__createdon,
    department AS sales_person__department,
    division AS sales_person__division,
    lastmodifiedby AS sales_person__lastmodifiedby,
    lastmodifieddatetime AS sales_person__lastmodifieddatetime,
    managerid AS sales_person__managerid,
    tegningsagentur AS sales_person__tegningsagentur,
    timezone AS sales_person__timezone,
    usernav_addressline1 AS sales_person__usernav_addressline1,
    usernav_assignmentuuid AS sales_person__usernav_assignmentuuid,
    usernav_city AS sales_person__usernav_city,
    usernav_dateofbirth AS sales_person__usernav_dateofbirth,
    usernav_defaultfullname AS sales_person__usernav_defaultfullname,
    usernav_defaultlocale AS sales_person__usernav_defaultlocale,
    usernav_department AS sales_person__usernav_department,
    usernav_displayname AS sales_person__usernav_displayname,
    usernav_division AS sales_person__usernav_division,
    usernav_email AS sales_person__usernav_email,
    usernav_empid AS sales_person__usernav_empid,
    usernav_firstname AS sales_person__usernav_firstname,
    usernav_futureleader AS sales_person__usernav_futureleader,
    usernav_gender AS sales_person__usernav_gender,
    usernav_hiredate AS sales_person__usernav_hiredate,
    usernav_isprimaryassignment AS sales_person__usernav_isprimaryassignment,
    usernav_jobcode AS sales_person__usernav_jobcode,
    usernav_keyposition AS sales_person__usernav_keyposition,
    usernav_lastmodified AS sales_person__usernav_lastmodified,
    usernav_lastmodifieddatetime AS sales_person__usernav_lastmodifieddatetime,
    usernav_lastmodifiedwithtz AS sales_person__usernav_lastmodifiedwithtz,
    usernav_lastname AS sales_person__usernav_lastname,
    usernav_location AS sales_person__usernav_location,
    usernav_loginmethod AS sales_person__usernav_loginmethod,
    usernav_matrixmanaged AS sales_person__usernav_matrixmanaged,
    usernav_newtoposition AS sales_person__usernav_newtoposition,
    usernav_potential AS sales_person__usernav_potential,
    usernav_scilastmodified AS sales_person__usernav_scilastmodified,
    usernav_status AS sales_person__usernav_status,
    usernav_teammemberssize AS sales_person__usernav_teammemberssize,
    usernav_timezone AS sales_person__usernav_timezone,
    usernav_title AS sales_person__usernav_title,
    usernav_totalteamsize AS sales_person__usernav_totalteamsize,
    usernav_userid AS sales_person__usernav_userid,
    usernav_username AS sales_person__usernav_username,
    usernav_zipcode AS sales_person__usernav_zipcode,
    FROM_ISO8601_TIMESTAMP(usernav_lastmodified) AS sales_person__modified_date,
    ROW_NUMBER() OVER (PARTITION BY usernav_username ORDER BY FROM_ISO8601_TIMESTAMP(usernav_lastmodified)::TIMESTAMP(6)) AS sales_person__record_version, /* cast(from_iso8601_timestamp(usernav_lastmodified) as timestamp(6)) AS sales_person__record_loaded_at */
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS sales_person__record_loaded_at
  FROM agreement.enr_sf_empjob_usernav
), _validity AS (
  SELECT
    *,
    CASE
      WHEN sales_person__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE sales_person__record_loaded_at
    END AS sales_person__record_valid_from, /* ROW_NUMBER() OVER (PARTITION BY sales_person__usernav_email ORDER BY sales_person__record_loaded_at) AS sales_person__record_version, */
    COALESCE(
      LEAD(sales_person__record_loaded_at) OVER (PARTITION BY sales_person__usernav_username ORDER BY sales_person__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS sales_person__record_valid_to
  /* sales_person__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS sales_person__is_current_record, */ /* CASE */ /*   WHEN sales_person__is_current_record */ /*  THEN sales_person__record_loaded_at */ /*   ELSE sales_person__record_valid_to */ /*  END AS sales_person__record_updated_at */
  FROM staging
), validity AS (
  SELECT
    *,
    sales_person__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS sales_person__is_current_record,
    CASE
      WHEN sales_person__is_current_record
      THEN sales_person__record_loaded_at
      ELSE sales_person__record_valid_to
    END AS sales_person__record_updated_at
  FROM _validity
), hooks AS (
  SELECT
    CONCAT('person__sales_person__sf|', sales_person__usernav_assignmentuuid) AS __hook__person__sales_person,
    CONCAT_WS(
      '~',
      'person__sales_person__sf|',
      sales_person__usernav_assignmentuuid,
      'epoch__valid_from|' || sales_person__record_valid_from::VARCHAR
    ) AS __pit_hook__person__sales_person,
    *
  FROM validity
)
SELECT
  __pit_hook__person__sales_person::VARBINARY,
  __hook__person__sales_person::VARBINARY,
  sales_person__businessUnit::VARCHAR,
  sales_person__company::VARCHAR,
  sales_person__contracttype::VARCHAR,
  sales_person__costcenter::VARCHAR,
  sales_person__countryofcompany::VARCHAR,
  sales_person__createddatetime::VARCHAR,
  sales_person__createdon::VARCHAR,
  sales_person__department::VARCHAR,
  sales_person__division::VARCHAR,
  sales_person__lastmodifiedby::VARCHAR,
  sales_person__lastmodifieddatetime::VARCHAR,
  sales_person__managerid::VARCHAR,
  sales_person__tegningsagentur::VARCHAR,
  sales_person__timezone::VARCHAR,
  sales_person__usernav_addressline1::VARCHAR,
  sales_person__usernav_assignmentuuid::VARCHAR,
  sales_person__usernav_city::VARCHAR,
  sales_person__usernav_dateofbirth::VARCHAR,
  sales_person__usernav_defaultfullname::VARCHAR,
  sales_person__usernav_defaultlocale::VARCHAR,
  sales_person__usernav_department::VARCHAR,
  sales_person__usernav_displayname::VARCHAR,
  sales_person__usernav_division::VARCHAR,
  sales_person__usernav_email::VARCHAR,
  sales_person__usernav_empid::VARCHAR,
  sales_person__usernav_firstname::VARCHAR,
  sales_person__usernav_futureleader::VARCHAR,
  sales_person__usernav_gender::VARCHAR,
  sales_person__usernav_hiredate::VARCHAR,
  sales_person__usernav_isprimaryassignment::VARCHAR,
  sales_person__usernav_jobcode::VARCHAR,
  sales_person__usernav_keyposition::VARCHAR,
  sales_person__usernav_lastmodified::VARCHAR,
  sales_person__usernav_lastmodifieddatetime::VARCHAR,
  sales_person__usernav_lastmodifiedwithtz::VARCHAR,
  sales_person__usernav_lastname::VARCHAR,
  sales_person__usernav_location::VARCHAR,
  sales_person__usernav_loginmethod::VARCHAR,
  sales_person__usernav_matrixmanaged::VARCHAR,
  sales_person__usernav_newtoposition::VARCHAR,
  sales_person__usernav_potential::VARCHAR,
  sales_person__usernav_scilastmodified::VARCHAR,
  sales_person__usernav_status::VARCHAR,
  sales_person__usernav_teammemberssize::VARCHAR,
  sales_person__usernav_timezone::VARCHAR,
  sales_person__usernav_title::VARCHAR,
  sales_person__usernav_totalteamsize::VARCHAR,
  sales_person__usernav_userid::VARCHAR,
  sales_person__usernav_username::VARCHAR,
  sales_person__usernav_zipcode::VARCHAR,
  sales_person__modified_date::TIMESTAMP(6),
  sales_person__record_loaded_at::TIMESTAMP,
  sales_person__record_updated_at::TIMESTAMP(6),
  sales_person__record_version::VARCHAR,
  sales_person__record_valid_from::TIMESTAMP,
  sales_person__record_valid_to::TIMESTAMP,
  sales_person__is_current_record::BOOLEAN
FROM hooks
WHERE
  1 = 1 AND sales_person__record_updated_at BETWEEN @start_dt AND @end_dt
