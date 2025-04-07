MODEL (
  name agreement.bag__tosca__agreement_premium,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key __pit_hook__agreement__agreement_premium
  ),
  tags hook,
  grain (__pit_hook__agreement__agreement_premium, __hook__agreement__agreement_premium),
  description 'Hook viewpoint of bag__tosca__agreement_premium data: Generated table for agreement.enr_tosca_policy_all',
  references (
    __hook__agreement__insurance_agreement
  ),
  column_descriptions (
    agreement_premium__afgangdato = 'Generated column for afgangdato',
    agreement_premium__afgangselskabkode = 'Generated column for afgangselskabkode',
    agreement_premium__afgangtype = 'Generated column for afgangtype',
    agreement_premium__bruttodaekningialtbeloeb = 'Generated column for bruttodaekningialtbeloeb',
    agreement_premium__forsident = 'Generated column for forsident',
    agreement_premium__gruppenr = 'Generated column for gruppenr',
    agreement_premium__helarligialtprm = 'Generated column for helarligialtprm',
    agreement_premium__ikraftdato = 'Generated column for ikraftdato',
    agreement_premium__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    agreement_premium__kafka_key = 'Generated column for kafka_key',
    agreement_premium__kafka_offset = 'Generated column for kafka_offset',
    agreement_premium__kafka_partition = 'Generated column for kafka_partition',
    agreement_premium__kafka_timestamp = 'Generated column for kafka_timestamp',
    agreement_premium__kafka_topic = 'Generated column for kafka_topic',
    agreement_premium__komplementerlobenr = 'Generated column for komplementerlobenr',
    agreement_premium__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    agreement_premium__meta_source_dts = 'Generated column for meta_source_dts',
    agreement_premium__minimumprm = 'Generated column for minimumprm',
    agreement_premium__operation = 'Generated column for operation',
    agreement_premium__policebelobtype = 'Generated column for policebelobtype',
    agreement_premium__policebruttobelob = 'Generated column for policebruttobelob',
    agreement_premium__policedekningtype = 'Generated column for policedekningtype',
    agreement_premium__policekategoritype = 'Generated column for policekategoritype',
    agreement_premium__policenettobelob = 'Generated column for policenettobelob',
    agreement_premium__policevariantident = 'Generated column for policevariantident',
    agreement_premium__produktbetegnelsetype = 'Generated column for produktbetegnelsetype',
    agreement_premium__t1_1 = 'Generated column for t1_1',
    agreement_premium__t2 = 'Generated column for t2',
    agreement_premium__tilgangselskabkode = 'Generated column for tilgangselskabkode',
    agreement_premium__tilgangtype = 'Generated column for tilgangtype',
    agreement_premium__record_loaded_at = 'Timestamp when this record was loaded into the system',
    agreement_premium__record_updated_at = 'Timestamp when this record was last updated',
    agreement_premium__record_version = 'Version number for this record',
    agreement_premium__record_valid_from = 'Timestamp from which this record version is valid',
    agreement_premium__record_valid_to = 'Timestamp until which this record version is valid',
    agreement_premium__is_current_record = 'Flag indicating if this is the current valid version of the record',
    __hook__agreement__agreement_premium = 'Reference hook to agreement hook',
    __hook__agreement__insurance_agreement = 'Reference hook to agreement hook',
    __pit_hook__agreement__agreement_premium = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    afgangdato AS agreement_premium__afgangdato,
    afgangselskabkode AS agreement_premium__afgangselskabkode,
    afgangtype AS agreement_premium__afgangtype,
    bruttodaekningialtbeloeb AS agreement_premium__bruttodaekningialtbeloeb,
    forsident AS agreement_premium__forsident,
    gruppenr AS agreement_premium__gruppenr,
    helarligialtprm AS agreement_premium__helarligialtprm,
    ikraftdato AS agreement_premium__ikraftdato,
    insuranceagreement_typename AS agreement_premium__insuranceagreement_typename,
    kafka_key AS agreement_premium__kafka_key,
    kafka_offset AS agreement_premium__kafka_offset,
    kafka_partition AS agreement_premium__kafka_partition,
    kafka_timestamp AS agreement_premium__kafka_timestamp,
    kafka_topic AS agreement_premium__kafka_topic,
    komplementerlobenr AS agreement_premium__komplementerlobenr,
    meta_kafka_dts AS agreement_premium__meta_kafka_dts,
    meta_source_dts AS agreement_premium__meta_source_dts,
    minimumprm AS agreement_premium__minimumprm,
    operation AS agreement_premium__operation,
    policebelobtype AS agreement_premium__policebelobtype,
    policebruttobelob AS agreement_premium__policebruttobelob,
    policedekningtype AS agreement_premium__policedekningtype,
    policekategoritype AS agreement_premium__policekategoritype,
    policenettobelob AS agreement_premium__policenettobelob,
    policevariantident AS agreement_premium__policevariantident,
    produktbetegnelsetype AS agreement_premium__produktbetegnelsetype,
    t1_1 AS agreement_premium__t1_1,
    t2 AS agreement_premium__t2,
    tilgangselskabkode AS agreement_premium__tilgangselskabkode,
    tilgangtype AS agreement_premium__tilgangtype,
    @parse_tosca_ts(t1_1, "agreement_premium__modified_date"),
    ROW_NUMBER() OVER (PARTITION BY policedekningtype, forsident ORDER BY DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f')) AS agreement_premium__record_version,
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS agreement_premium__record_loaded_at
  FROM agreement.ehs_tosca_policy1
), _validity AS (
  SELECT
    *,
    CASE
      WHEN agreement_premium__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE agreement_premium__record_loaded_at
    END AS agreement_premium__record_valid_from, /*  ROW_NUMBER() OVER (PARTITION BY agreement_premium__policedekningtype ORDER BY agreement_premium__record_loaded_at) AS agreement_premium__record_version, */
    COALESCE(
      LEAD(agreement_premium__record_loaded_at) OVER (PARTITION BY agreement_premium__policedekningtype, agreement_premium__forsident ORDER BY agreement_premium__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS agreement_premium__record_valid_to
  /* agreement_premium__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS agreement_premium__is_current_record, */ /* CASE */ /*   WHEN agreement_premium__is_current_record */ /* THEN agreement_premium__record_loaded_at */ /* ELSE agreement_premium__record_valid_to */ /* END AS agreement_premium__record_updated_at */
  FROM staging
), validity AS (
  SELECT
    *,
    agreement_premium__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS agreement_premium__is_current_record,
    CASE
      WHEN agreement_premium__is_current_record
      THEN agreement_premium__record_loaded_at
      ELSE agreement_premium__record_valid_to
    END AS agreement_premium__record_updated_at
  FROM _validity
), hooks AS (
  SELECT
    CONCAT(
      'agreement__agreement_premium__tosca|',
      agreement_premium__policedekningtype,
      agreement_premium__policevariantident
    ) AS __hook__agreement__agreement_premium,
    CONCAT(
      'activity__agreement_status_change_activity__tosca|',
      agreement_premium__policevariantident
    ) AS __hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      __hook__agreement__agreement_premium,
      'epoch__valid_from|' || agreement_premium__record_valid_from::VARCHAR
    ) AS __pit_hook__agreement__agreement_premium,
    *
  FROM validity
)
SELECT
  __pit_hook__agreement__agreement_premium::VARBINARY,
  __hook__agreement__agreement_premium::VARBINARY,
  __hook__agreement__insurance_agreement::VARBINARY,
  agreement_premium__afgangdato::VARCHAR,
  agreement_premium__afgangselskabkode::VARCHAR,
  agreement_premium__afgangtype::VARCHAR,
  agreement_premium__bruttodaekningialtbeloeb::VARCHAR,
  agreement_premium__forsident::VARCHAR,
  agreement_premium__gruppenr::VARCHAR,
  agreement_premium__helarligialtprm::VARCHAR,
  agreement_premium__ikraftdato::VARCHAR,
  agreement_premium__insuranceagreement_typename::VARCHAR,
  agreement_premium__kafka_key::VARCHAR,
  agreement_premium__kafka_offset::BIGINT,
  agreement_premium__kafka_partition::VARCHAR,
  agreement_premium__kafka_timestamp::BIGINT,
  agreement_premium__kafka_topic::VARCHAR,
  agreement_premium__komplementerlobenr::VARCHAR,
  agreement_premium__meta_kafka_dts::VARCHAR,
  agreement_premium__meta_source_dts::VARCHAR,
  agreement_premium__minimumprm::VARCHAR,
  agreement_premium__operation::VARCHAR,
  agreement_premium__policebelobtype::VARCHAR,
  agreement_premium__policebruttobelob::VARCHAR,
  agreement_premium__policedekningtype::VARCHAR,
  agreement_premium__policekategoritype::VARCHAR,
  agreement_premium__policenettobelob::VARCHAR,
  agreement_premium__policevariantident::VARCHAR,
  agreement_premium__produktbetegnelsetype::VARCHAR,
  agreement_premium__t1_1::VARCHAR,
  agreement_premium__t2::VARCHAR,
  agreement_premium__tilgangselskabkode::VARCHAR,
  agreement_premium__tilgangtype::VARCHAR,
  agreement_premium__modified_date::TIMESTAMP(6),
  agreement_premium__record_loaded_at::TIMESTAMP,
  agreement_premium__record_updated_at::TIMESTAMP(6),
  agreement_premium__record_version::VARCHAR,
  agreement_premium__record_valid_from::TIMESTAMP,
  agreement_premium__record_valid_to::TIMESTAMP,
  agreement_premium__is_current_record::BOOLEAN
FROM hooks
WHERE
  1 = 1 AND agreement_premium__record_updated_at BETWEEN @start_dt AND @end_dt
