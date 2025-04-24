MODEL (
  name agreement.bag__tosca__agreement_status_change_activity,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__activity__agreement_status_change_activity
  ),
  tags hook,
  grain (
    _pit_hook__activity__agreement_status_change_activity,
    _hook__activity__agreement_status_change_activity
  ),
  description 'Hook viewpoint of bag__tosca__agreement_status_change_activity data: Generated table for agreement.enr_sagstyrakt_bu',
  references (__hook__person__seller, _hook__agreement__insurance_agreement),
  column_descriptions (
    agreement_status_change_activity__aktivitetbeskrivelse = 'Generated column for aktivitetbeskrivelse',
    agreement_status_change_activity__aktivitetdato = 'Generated column for aktivitetdato',
    agreement_status_change_activity__aktivitetnr = 'Generated column for aktivitetnr',
    agreement_status_change_activity__aktivitettype = 'Generated column for aktivitettype',
    agreement_status_change_activity__edi = 'Generated column for edi',
    agreement_status_change_activity__ffnr = 'Generated column for ffnr',
    agreement_status_change_activity__fors = 'Generated column for fors',
    agreement_status_change_activity__kafka_key = 'Generated column for kafka_key',
    agreement_status_change_activity__kafka_offset = 'Generated column for kafka_offset',
    agreement_status_change_activity__kafka_partition = 'Generated column for kafka_partition',
    agreement_status_change_activity__kafka_timestamp = 'Generated column for kafka_timestamp',
    agreement_status_change_activity__kafka_topic = 'Generated column for kafka_topic',
    agreement_status_change_activity__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    agreement_status_change_activity__mfen = 'Generated column for mfen',
    agreement_status_change_activity__operation = 'Generated column for operation',
    agreement_status_change_activity__opretdato = 'Generated column for opretdato',
    agreement_status_change_activity__opretid = 'Generated column for opretid',
    agreement_status_change_activity__oprettid = 'Generated column for oprettid',
    agreement_status_change_activity__t1_1 = 'Generated column for t1_1',
    agreement_status_change_activity__t2 = 'Generated column for t2',
    agreement_status_change_activity__uska = 'Generated column for uska',
    agreement_status_change_activity__vaid = 'Generated column for vaid',
    agreement_status_change_activity__meta_source_dts = 'Generated column for meta_source_dts',
    agreement_status_change_activity__id = 'Generated column for id',
    agreement_status_change_activity__record_loaded_at = 'Timestamp when this record was loaded into the system',
    agreement_status_change_activity__record_updated_at = 'Timestamp when this record was last updated',
    agreement_status_change_activity__record_version = 'Version number for this record',
    agreement_status_change_activity__record_valid_from = 'Timestamp from which this record version is valid',
    agreement_status_change_activity__record_valid_to = 'Timestamp until which this record version is valid',
    agreement_status_change_activity__is_current_record = 'Flag indicating if this is the current valid version of the record',
    _hook__activity__agreement_status_change_activity = 'Reference hook to activity hook',
    _hook__person__seller = 'Reference hook to person hook',
    _hook__agreement__insurance_agreement = 'Reference hook to agreement hook',
    _pit_hook__activity__agreement_status_change_activity = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    aktivitetbeskrivelse AS agreement_status_change_activity__aktivitetbeskrivelse,
    aktivitetdato AS agreement_status_change_activity__aktivitetdato,
    aktivitetnr AS agreement_status_change_activity__aktivitetnr,
    aktivitettype AS agreement_status_change_activity__aktivitettype,
    edi AS agreement_status_change_activity__edi,
    ffnr AS agreement_status_change_activity__ffnr,
    fors AS agreement_status_change_activity__fors,
    kafka_key AS agreement_status_change_activity__kafka_key,
    kafka_offset AS agreement_status_change_activity__kafka_offset,
    kafka_partition AS agreement_status_change_activity__kafka_partition,
    kafka_timestamp AS agreement_status_change_activity__kafka_timestamp,
    kafka_topic AS agreement_status_change_activity__kafka_topic,
    meta_kafka_dts AS agreement_status_change_activity__meta_kafka_dts,
    mfen AS agreement_status_change_activity__mfen,
    operation AS agreement_status_change_activity__operation,
    opretdato AS agreement_status_change_activity__opretdato,
    opretid AS agreement_status_change_activity__opretid,
    oprettid AS agreement_status_change_activity__oprettid,
    t1_1 AS agreement_status_change_activity__t1_1,
    t2 AS agreement_status_change_activity__t2,
    uska AS agreement_status_change_activity__uska,
    @hex_to_decimal2(vaid) AS agreement_status_change_activity__vaid,
    meta_source_dts AS agreement_status_change_activity__meta_source_dts,
    id AS agreement_status_change_activity__id,
    @parse_tosca_ts(t1_1, "agreement_status_change_activity__modified_date"),
    ROW_NUMBER() OVER (PARTITION BY aktivitetnr ORDER BY FROM_UNIXTIME(kafka_timestamp / 1000.0)) AS agreement_status_change_activity__record_version, /* modified_date AS agreement_status_change_activity__modified_date, */
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS agreement_status_change_activity__record_loaded_at
  FROM agreement.ehs_tosca_sagstyrakt1
), validity1 AS (
  SELECT
    *,
    CASE
      WHEN agreement_status_change_activity__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE agreement_status_change_activity__record_loaded_at
    END AS agreement_status_change_activity__record_valid_from, /*  ROW_NUMBER() OVER (PARTITION BY agreement_status_change_activity__aktivitetnr ORDER BY agreement_status_change_activity__record_loaded_at) AS agreement_status_change_activity__record_version, */
    COALESCE(
      LEAD(agreement_status_change_activity__record_loaded_at) OVER (PARTITION BY agreement_status_change_activity__aktivitetnr ORDER BY agreement_status_change_activity__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS agreement_status_change_activity__record_valid_to
  /*  agreement_status_change_activity__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS agreement_status_change_activity__is_current_record, */ /*  CASE */ /*  WHEN agreement_status_change_activity__is_current_record */ /*    THEN agreement_status_change_activity__record_loaded_at */ /*  ELSE agreement_status_change_activity__record_valid_to */ /* END AS agreement_status_change_activity__record_updated_at */
  FROM staging
), validity2 AS (
  SELECT
    *,
    agreement_status_change_activity__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS agreement_status_change_activity__is_current_record,
    CASE
      WHEN agreement_status_change_activity__is_current_record
      THEN agreement_status_change_activity__record_loaded_at
      ELSE agreement_status_change_activity__record_valid_to
    END AS agreement_status_change_activity__record_updated_at
  FROM validity1
), hooks AS (
  SELECT
    CONCAT(
      'activity__agreement_status_change_activity__tosca|',
      agreement_status_change_activity__aktivitetnr
    ) AS _hook__activity__agreement_status_change_activity,
    CONCAT('person__seller__sf|', agreement_status_change_activity__opretid) AS _hook__person__seller,
    CONCAT('agreement__insurance_agreement__tosca|', agreement_status_change_activity__vaid) AS _hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      _hook__activity__agreement_status_change_activity,
      'epoch__valid_from|' || agreement_status_change_activity__record_valid_from::VARCHAR
    ) AS _pit_hook__activity__agreement_status_change_activity,
    *
  FROM validity2
)
SELECT
  _pit_hook__activity__agreement_status_change_activity::VARBINARY,
  _hook__activity__agreement_status_change_activity::VARBINARY,
  _hook__person__seller::VARBINARY,
  _hook__agreement__insurance_agreement::VARBINARY,
  agreement_status_change_activity__aktivitetbeskrivelse::VARCHAR,
  agreement_status_change_activity__aktivitetdato::VARCHAR,
  agreement_status_change_activity__aktivitetnr::VARCHAR,
  agreement_status_change_activity__aktivitettype::VARCHAR,
  agreement_status_change_activity__edi::VARCHAR,
  agreement_status_change_activity__ffnr::VARCHAR,
  agreement_status_change_activity__fors::VARCHAR,
  agreement_status_change_activity__kafka_key::VARCHAR,
  agreement_status_change_activity__kafka_offset::BIGINT,
  agreement_status_change_activity__kafka_partition::VARCHAR,
  agreement_status_change_activity__kafka_timestamp::BIGINT,
  agreement_status_change_activity__kafka_topic::VARCHAR,
  agreement_status_change_activity__meta_kafka_dts::VARCHAR,
  agreement_status_change_activity__mfen::VARCHAR,
  agreement_status_change_activity__operation::VARCHAR,
  agreement_status_change_activity__opretdato::VARCHAR,
  agreement_status_change_activity__opretid::VARCHAR,
  agreement_status_change_activity__oprettid::VARCHAR,
  agreement_status_change_activity__t1_1::VARCHAR,
  agreement_status_change_activity__t2::VARCHAR,
  agreement_status_change_activity__uska::VARCHAR,
  agreement_status_change_activity__vaid::VARCHAR,
  agreement_status_change_activity__meta_source_dts::VARCHAR,
  agreement_status_change_activity__id::BIGINT,
  agreement_status_change_activity__modified_date::TIMESTAMP(6),
  agreement_status_change_activity__record_loaded_at::TIMESTAMP,
  agreement_status_change_activity__record_updated_at::TIMESTAMP(6),
  agreement_status_change_activity__record_version::VARCHAR,
  agreement_status_change_activity__record_valid_from::TIMESTAMP,
  agreement_status_change_activity__record_valid_to::TIMESTAMP,
  agreement_status_change_activity__is_current_record::BOOLEAN
FROM hooks
WHERE
  1 = 1
  AND agreement_status_change_activity__record_updated_at BETWEEN @start_dt AND @end_dt
