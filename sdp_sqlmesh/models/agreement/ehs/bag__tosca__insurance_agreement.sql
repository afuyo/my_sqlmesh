MODEL (
  name agreement.bag__tosca__insurance_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__agreement__insurance_agreement,
    lookback 93
  ),
  interval_unit 'day',
  tags hook,
  grain (_pit_hook__agreement__insurance_agreement, _hook__agreement__insurance_agreement),
  description 'Hook viewpoint of bag__tosca__insurance_agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    insurance_agreement__afgangdato = 'Generated column for afgangdato',
    insurance_agreement__afgangselskabkode = 'Generated column for afgangselskabkode',
    insurance_agreement__afgangtype = 'Generated column for afgangtype',
    insurance_agreement__forsident = 'Generated column for forsident',
    insurance_agreement__gruppenr = 'Generated column for gruppenr',
    insurance_agreement__ikraftdato = 'Generated column for ikraftdato',
    insurance_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    insurance_agreement__kafka_key = 'Generated column for kafka_key',
    insurance_agreement__kafka_offset = 'Generated column for kafka_offset',
    insurance_agreement__kafka_partition = 'Generated column for kafka_partition',
    insurance_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    insurance_agreement__kafka_topic = 'Generated column for kafka_topic',
    insurance_agreement__komplementerlobenr = 'Generated column for komplementerlobenr',
    insurance_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    insurance_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    insurance_agreement__operation = 'Generated column for operation',
    insurance_agreement__policevariantident = 'Generated column for policevariantident',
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
    _hook__agreement__insurance_agreement = 'Reference hook to agreement hook',
    _pit_hook__agreement__insurance_agreement = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging1 /*  should be fixed now AND policevariantident <> '16126296316443480977' /* generate multipel records match fro t1_1 20241005005057833971 and 20241005005057833881 probably need to start using varchar instead of timestamp for this one. */ */ AS (
  SELECT
    afgangdato AS insurance_agreement__afgangdato,
    afgangselskabkode AS insurance_agreement__afgangselskabkode,
    afgangtype AS insurance_agreement__afgangtype,
    forsident AS insurance_agreement__forsident,
    gruppenr AS insurance_agreement__gruppenr,
    ikraftdato AS insurance_agreement__ikraftdato,
    insuranceagreement_typename AS insurance_agreement__insuranceagreement_typename,
    CASE
      WHEN insuranceagreement_typename IN ('POLICY', 'POLICY_H')
      THEN 'POLI'
      ELSE 'PREP'
    END AS insurance_agreement__insurance_agreement_kind,
    kafka_key AS insurance_agreement__kafka_key,
    kafka_offset AS insurance_agreement__kafka_offset,
    kafka_partition AS insurance_agreement__kafka_partition,
    kafka_timestamp AS insurance_agreement__kafka_timestamp,
    kafka_topic AS insurance_agreement__kafka_topic,
    komplementerlobenr AS insurance_agreement__komplementerlobenr,
    meta_kafka_dts AS insurance_agreement__meta_kafka_dts,
    meta_source_dts AS insurance_agreement__meta_source_dts,
    operation AS insurance_agreement__operation,
    policevariantident AS insurance_agreement__policevariantident,
    produktbetegnelsetype AS insurance_agreement__produktbetegnelsetype,
    t1_1 AS insurance_agreement__t1_1,
    t2 AS insurance_agreement__t2,
    tilgangselskabkode AS insurance_agreement__tilgangselskabkode,
    tilgangtype AS insurance_agreement__tilgangtype,
    @parse_tosca_ts(t1_1, "insurance_agreement__modified_date"),
    ROW_NUMBER() OVER (PARTITION BY forsident ORDER BY DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f')) AS insurance_agreement__record_version,
    @parse_tosca_date(t1_1)::TIMESTAMP(6) AS insurance_agreement__record_loaded_at
  FROM agreement.ehs__tosca__deduped__policies
  WHERE
    1 = 1
), validity1 AS (
  SELECT
    *,
    CASE
      WHEN insurance_agreement__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE insurance_agreement__record_loaded_at
    END AS insurance_agreement__record_valid_from,
    CASE
      WHEN insurance_agreement__record_version = 1
      THEN '1970-01-01 00:00:00'
      ELSE insurance_agreement__t1_1
    END AS insurance_agreement__record_valid_from_txt,
    COALESCE(
      LEAD(insurance_agreement__record_loaded_at) OVER (PARTITION BY insurance_agreement__forsident ORDER BY insurance_agreement__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS insurance_agreement__record_valid_to
  FROM staging1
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
    CONCAT_WS(
      '~',
      'agreement__insurance_agreement__tosca|',
      insurance_agreement__policevariantident,
      insurance_agreement__insurance_agreement_kind
    ) AS _hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      _hook__agreement__insurance_agreement,
      'epoch__valid_from|' || insurance_agreement__record_valid_from_txt
    ) AS _pit_hook__agreement__insurance_agreement,
    *
  FROM validity2
)
SELECT
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _hook__agreement__insurance_agreement::VARBINARY,
  insurance_agreement__afgangdato::VARCHAR,
  insurance_agreement__afgangselskabkode::VARCHAR,
  insurance_agreement__afgangtype::VARCHAR,
  insurance_agreement__forsident::VARCHAR,
  insurance_agreement__gruppenr::VARCHAR,
  insurance_agreement__ikraftdato::VARCHAR,
  insurance_agreement__insuranceagreement_typename::VARCHAR,
  insurance_agreement__insurance_agreement_kind::VARCHAR,
  insurance_agreement__kafka_key::VARCHAR,
  insurance_agreement__kafka_offset::BIGINT,
  insurance_agreement__kafka_partition::VARCHAR,
  insurance_agreement__kafka_timestamp::BIGINT,
  insurance_agreement__kafka_topic::VARCHAR,
  insurance_agreement__komplementerlobenr::VARCHAR,
  insurance_agreement__meta_kafka_dts::VARCHAR,
  insurance_agreement__meta_source_dts::VARCHAR,
  insurance_agreement__operation::VARCHAR,
  insurance_agreement__policevariantident::VARCHAR,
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
  insurance_agreement__is_current_record::BOOLEAN,
  @generate_invocation_id(agreement.bag__tosca__insurance_agreement) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM hooks
WHERE
  1 = 1 AND insurance_agreement__record_updated_at BETWEEN @start_dt AND @end_dt
