MODEL (
  name agreement.bag__tosca__insurance_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key __pit_hook__agreement__insurance_agreement
  ),
  tags hook,
  grain (
    __pit_hook__agreement__insurance_agreement,
    __hook__agreement__insurance_agreement
  ),
  description 'Hook viewpoint of bag__tosca__insurance_agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    insurance_agreement__afgangdato = 'Generated column for afgangdato',
    insurance_agreement__afgangselskabkode = 'Generated column for afgangselskabkode',
    insurance_agreement__afgangtype = 'Generated column for afgangtype',
    insurance_agreement__forsident /*  insurance_agreement__bruttodaekningialtbeloeb = 'Generated column for bruttodaekningialtbeloeb', */ = 'Generated column for forsident',
    insurance_agreement__gruppenr = 'Generated column for gruppenr',
    insurance_agreement__ikraftdato /*   insurance_agreement__helarligialtprm = 'Generated column for helarligialtprm', */ = 'Generated column for ikraftdato',
    insurance_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    insurance_agreement__kafka_key = 'Generated column for kafka_key',
    insurance_agreement__kafka_offset = 'Generated column for kafka_offset',
    insurance_agreement__kafka_partition = 'Generated column for kafka_partition',
    insurance_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    insurance_agreement__kafka_topic = 'Generated column for kafka_topic',
    insurance_agreement__komplementerlobenr = 'Generated column for komplementerlobenr',
    insurance_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    insurance_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    insurance_agreement__operation /* insurance_agreement__minimumprm = 'Generated column for minimumprm', */ = 'Generated column for operation',
    insurance_agreement__policevariantident /* insurance_agreement__policebelobtype = 'Generated column for policebelobtype', */ /* insurance_agreement__policebruttobelob = 'Generated column for policebruttobelob', */ /* insurance_agreement__policedekningtype = 'Generated column for policedekningtype', */ /*  insurance_agreement__policekategoritype = 'Generated column for policekategoritype', */ /*  insurance_agreement__policenettobelob = 'Generated column for policenettobelob', */ = 'Generated column for policevariantident',
    insurance_agreement__produktbetegnelsetype = 'Generated column for produktbetegnelsetype',
    insurance_agreement__t1_1 = 'Generated column for t1_1',
    insurance_agreement__t2 = 'Generated column for t2',
    insurance_agreement__tilgangselskabkode = 'Generated column for tilgangselskabkode',
    insurance_agreement__tilgangtype = 'Generated column for tilgangtype',
    insurance_agreement__record_loaded_at = 'Timestamp when this record was loaded into the system',
    insurance_agreement__record_updated_at = 'Timestamp when this record was last updated',
    insurance_agreement__record_version = 'Version number for this record',
    insurance_agreement__record_valid_from = 'Timestamp from which this record version is valid',
    insurance_agreement__record_valid_to = 'Timestamp until which this record version is valid',
    insurance_agreement__is_current_record = 'Flag indicating if this is the current valid version of the record',
    __hook__agreement__insurance_agreement = 'Reference hook to agreement hook',
    __pit_hook__agreement__insurance_agreement = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    afgangdato AS insurance_agreement__afgangdato,
    afgangselskabkode AS insurance_agreement__afgangselskabkode,
    afgangtype AS insurance_agreement__afgangtype,
    forsident AS insurance_agreement__forsident, /*  bruttodaekningialtbeloeb AS insurance_agreement__bruttodaekningialtbeloeb, */
    gruppenr AS insurance_agreement__gruppenr,
    ikraftdato AS insurance_agreement__ikraftdato, /* helarligialtprm AS insurance_agreement__helarligialtprm, */
    insuranceagreement_typename AS insurance_agreement__insuranceagreement_typename,
    kafka_key AS insurance_agreement__kafka_key,
    kafka_offset AS insurance_agreement__kafka_offset,
    kafka_partition AS insurance_agreement__kafka_partition,
    kafka_timestamp AS insurance_agreement__kafka_timestamp,
    kafka_topic AS insurance_agreement__kafka_topic,
    komplementerlobenr AS insurance_agreement__komplementerlobenr,
    meta_kafka_dts AS insurance_agreement__meta_kafka_dts,
    meta_source_dts AS insurance_agreement__meta_source_dts,
    operation AS insurance_agreement__operation, /*  minimumprm AS insurance_agreement__minimumprm, */
    policevariantident AS insurance_agreement__policevariantident, /*  policebelobtype AS insurance_agreement__policebelobtype, */ /* policebruttobelob AS insurance_agreement__policebruttobelob, */ /*   policedekningtype AS insurance_agreement__policedekningtype, */ /*   policekategoritype AS insurance_agreement__policekategoritype, */ /*    policenettobelob AS insurance_agreement__policenettobelob, */
    produktbetegnelsetype AS insurance_agreement__produktbetegnelsetype,
    t1_1 AS insurance_agreement__t1_1,
    t2 AS insurance_agreement__t2,
    tilgangselskabkode AS insurance_agreement__tilgangselskabkode,
    tilgangtype AS insurance_agreement__tilgangtype,
    @parse_tosca_ts(t1_1, "insurance_agreement__modified_date"), /* modified_date AS insurance_agreement__modified_date, */
    ROW_NUMBER() OVER (PARTITION BY insurance_agreement__policevariantident ORDER BY FROM_UNIXTIME(kafka_timestamp / 1000.0)) AS insurance_agreement__record_version,
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS insurance_agreement__record_loaded_at
  FROM agreement.ehs_tosca_pol
), validity1 AS (
  SELECT
    *,
    CASE
      WHEN insurance_agreement__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE insurance_agreement__record_loaded_at
    END AS insurance_agreement__record_valid_from, /* ROW_NUMBER() OVER (PARTITION BY insurance_agreement__policevariantident ORDER BY insurance_agreement__record_loaded_at) AS insurance_agreement__record_version, */
    COALESCE(
      LEAD(insurance_agreement__record_loaded_at) OVER (PARTITION BY insurance_agreement__policevariantident ORDER BY insurance_agreement__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS insurance_agreement__record_valid_to
  /* insurance_agreement__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS insurance_agreement__is_current_record, */ /* CASE */ /* WHEN insurance_agreement__is_current_record */ /* THEN insurance_agreement__record_loaded_at */ /* ELSE insurance_agreement__record_valid_to */ /* END AS insurance_agreement__record_updated_at */
  FROM staging
), validity2 AS (
  SELECT
    *,
    insurance_agreement__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS insurance_agreement__is_current_record,
    CASE
      WHEN insurance_agreement__is_current_record
      THEN insurance_agreement__record_loaded_at
      ELSE insurance_agreement__record_valid_to
    END AS insurance_agreement__record_updated_at
  FROM validity1
), hooks AS (
  SELECT
    CONCAT('agreement__insurance_agreement__tosca|', insurance_agreement__policevariantident) AS __hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      __hook__agreement__insurance_agreement,
      'epoch__valid_from|' || insurance_agreement__record_valid_from::VARCHAR
    ) AS __pit_hook__agreement__insurance_agreement,
    *
  FROM validity2
)
SELECT
  __pit_hook__agreement__insurance_agreement::VARBINARY,
  __hook__agreement__insurance_agreement::VARBINARY,
  insurance_agreement__afgangdato::VARCHAR,
  insurance_agreement__afgangselskabkode::VARCHAR,
  insurance_agreement__afgangtype::VARCHAR,
  insurance_agreement__forsident /*  insurance_agreement__bruttodaekningialtbeloeb::TEXT, */::VARCHAR,
  insurance_agreement__gruppenr::VARCHAR,
  insurance_agreement__ikraftdato /* insurance_agreement__helarligialtprm::TEXT, */::VARCHAR,
  insurance_agreement__insuranceagreement_typename::VARCHAR,
  insurance_agreement__kafka_key::VARCHAR,
  insurance_agreement__kafka_offset::BIGINT,
  insurance_agreement__kafka_partition::VARCHAR,
  insurance_agreement__kafka_timestamp::BIGINT,
  insurance_agreement__kafka_topic::VARCHAR,
  insurance_agreement__komplementerlobenr::VARCHAR,
  insurance_agreement__meta_kafka_dts::VARCHAR,
  insurance_agreement__meta_source_dts::VARCHAR,
  insurance_agreement__operation /* insurance_agreement__minimumprm::TEXT, */::VARCHAR,
  insurance_agreement__policevariantident /* insurance_agreement__policebelobtype::TEXT, */ /* insurance_agreement__policebruttobelob::TEXT, */ /* insurance_agreement__policedekningtype::TEXT, */ /*  insurance_agreement__policekategoritype::TEXT, */ /* insurance_agreement__policenettobelob::TEXT, */::VARCHAR,
  insurance_agreement__produktbetegnelsetype::VARCHAR,
  insurance_agreement__t1_1::VARCHAR,
  insurance_agreement__t2::VARCHAR,
  insurance_agreement__tilgangselskabkode::VARCHAR,
  insurance_agreement__tilgangtype::VARCHAR,
  insurance_agreement__modified_date::TIMESTAMP(6),
  insurance_agreement__record_loaded_at::TIMESTAMP,
  insurance_agreement__record_updated_at::TIMESTAMP(6),
  insurance_agreement__record_version::VARCHAR,
  insurance_agreement__record_valid_from::TIMESTAMP,
  insurance_agreement__record_valid_to::TIMESTAMP,
  insurance_agreement__is_current_record::BOOLEAN
FROM hooks
WHERE
  1 = 1 AND insurance_agreement__record_updated_at BETWEEN @start_dt AND @end_dt
