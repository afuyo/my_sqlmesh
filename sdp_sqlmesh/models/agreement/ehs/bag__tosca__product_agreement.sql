MODEL (
  name agreement.bag__tosca__product_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__agreement__product_agreement,
    batch_size 10
  ),
  start '2021-01-01',
  cron '@daily',
  partitioned_by MONTH(product_agreement__record_updated_at),
  tags hook,
  grain (_pit_hook__agreement__product_agreement, _hook__agreement__product_agreement),
  description 'Hook viewpoint of bag__tosca__product_agreement data: Generated table for agreement.enr_tosca_policy_all',
  references (
    _hook__agreement__insurance_agreement
  ),
  column_descriptions (
    product_agreement__afgangdato = 'Generated column for afgangdato',
    product_agreement__afgangselskabkode = 'Generated column for afgangselskabkode',
    product_agreement__afgangtype = 'Generated column for afgangtype',
    product_agreement__bruttodaekningialtbeloeb = 'Generated column for bruttodaekningialtbeloeb',
    product_agreement__forsident = 'Generated column for forsident',
    product_agreement__gruppenr = 'Generated column for gruppenr',
    product_agreement__helarligialtprm = 'Generated column for helarligialtprm',
    product_agreement__ikraftdato = 'Generated column for ikraftdato',
    product_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    product_agreement__kafka_key = 'Generated column for kafka_key',
    product_agreement__kafka_offset = 'Generated column for kafka_offset',
    product_agreement__kafka_partition = 'Generated column for kafka_partition',
    product_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    product_agreement__kafka_topic = 'Generated column for kafka_topic',
    product_agreement__komplementerlobenr = 'Generated column for komplementerlobenr',
    product_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    product_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    product_agreement__minimumprm = 'Generated column for minimumprm',
    product_agreement__operation = 'Generated column for operation',
    product_agreement__policebelobtype = 'Generated column for policebelobtype',
    product_agreement__policebruttobelob = 'Generated column for policebruttobelob',
    product_agreement__policedekningtype = 'Generated column for policedekningtype',
    product_agreement__policekategoritype = 'Generated column for policekategoritype',
    product_agreement__policenettobelob = 'Generated column for policenettobelob',
    product_agreement__policevariantident = 'Generated column for policevariantident',
    product_agreement__produktbetegnelsetype = 'Generated column for produktbetegnelsetype',
    product_agreement__t1_1 = 'Generated column for t1_1',
    product_agreement__t2 = 'Generated column for t2',
    product_agreement__tilgangselskabkode = 'Generated column for tilgangselskabkode',
    product_agreement__tilgangtype = 'Generated column for tilgangtype',
    product_agreement__record_loaded_at = 'Timestamp when this record was loaded into the system',
    product_agreement__record_updated_at = 'Timestamp when this record was last updated',
    product_agreement__record_version = 'Version number for this record',
    product_agreement__record_valid_from = 'Timestamp from which this record version is valid',
    product_agreement__record_valid_to = 'Timestamp until which this record version is valid',
    product_agreement__is_current_record = 'Flag indicating if this is the current valid version of the record',
    _hook__agreement__product_agreement = 'Reference hook to agreement hook',
    _hook__agreement__insurance_agreement = 'Reference hook to agreement hook',
    _pit_hook__agreement__product_agreement = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    afgangdato AS product_agreement__afgangdato,
    afgangselskabkode AS product_agreement__afgangselskabkode,
    afgangtype AS product_agreement__afgangtype,
    bruttodaekningialtbeloeb AS product_agreement__bruttodaekningialtbeloeb,
    forsident AS product_agreement__forsident,
    gruppenr AS product_agreement__gruppenr,
    helarligialtprm AS product_agreement__helarligialtprm,
    ikraftdato AS product_agreement__ikraftdato,
    insuranceagreement_typename AS product_agreement__insuranceagreement_typename,
    CASE
      WHEN insuranceagreement_typename IN ('POLICY', 'POLICY_H')
      THEN 'POLI'
      ELSE 'PREP'
    END AS produc_agreement__insurancea_agreement_kind,
    kafka_key AS product_agreement__kafka_key,
    kafka_offset AS product_agreement__kafka_offset,
    kafka_partition AS product_agreement__kafka_partition,
    kafka_timestamp AS product_agreement__kafka_timestamp,
    kafka_topic AS product_agreement__kafka_topic,
    komplementerlobenr AS product_agreement__komplementerlobenr,
    meta_kafka_dts AS product_agreement__meta_kafka_dts,
    meta_source_dts AS product_agreement__meta_source_dts,
    minimumprm AS product_agreement__minimumprm,
    operation AS product_agreement__operation,
    policebelobtype AS product_agreement__policebelobtype,
    policebruttobelob AS product_agreement__policebruttobelob,
    policedekningtype AS product_agreement__policedekningtype,
    policekategoritype AS product_agreement__policekategoritype,
    policenettobelob AS product_agreement__policenettobelob,
    policevariantident AS product_agreement__policevariantident,
    produktbetegnelsetype AS product_agreement__produktbetegnelsetype,
    t1_1 AS product_agreement__t1_1,
    t2 AS product_agreement__t2,
    tilgangselskabkode AS product_agreement__tilgangselskabkode,
    tilgangtype AS product_agreement__tilgangtype,
    insurance_agreement__modified_date AS product_agreement__modified_date,
    insurance_agreement__record_loaded_at AS product_agreement__record_loaded_at,
    insurance_agreement__record_updated_at AS product_agreement__record_updated_at,
    insurance_agreement__record_valid_from AS product_agreement__record_valid_from,
    insurance_agreement__record_valid_to AS product_agreement__record_valid_to,
    insurance_agreement__is_current_record AS product_agreement__is_current_record,
    b.insurance_agreement__record_version AS product_agreement__record_version /* ROW_NUMBER() OVER (PARTITION BY policedekningtype, forsident ORDER BY DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f')) AS product_agreement__record_version */
  FROM agreement.ehs__tosca__deduped__premiums AS a
  LEFT JOIN agreement.bag__tosca__insurance_agreement AS b /* we will inherit history from insurance agreement */
    ON a.forsident = b.insurance_agreement__forsident
    AND a.policevariantident = b.insurance_agreement__policevariantident
    AND a.insuranceagreement_typename = b.insurance_agreement__insuranceagreement_typename
    AND a.t1_1 = b.insurance_agreement__t1_1
  WHERE
    1 = 1
), hooks AS (
  SELECT
    CONCAT_WS(
      '~',
      'agreement__product_agreement__tosca|',
      product_agreement__policedekningtype,
      product_agreement__policevariantident,
      produc_agreement__insurancea_agreement_kind
    ) AS _hook__agreement__product_agreement,
    CONCAT_WS(
      '~',
      'agreement__insurance_agreement__tosca|',
      product_agreement__policevariantident,
      produc_agreement__insurancea_agreement_kind
    ) AS _hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      _hook__agreement__product_agreement,
      'epoch__valid_from|' || product_agreement__record_valid_from::VARCHAR
    ) AS _pit_hook__agreement__product_agreement,
    *
  FROM staging
)
SELECT
  _pit_hook__agreement__product_agreement::VARBINARY,
  _hook__agreement__product_agreement::VARBINARY,
  _hook__agreement__insurance_agreement::VARBINARY,
  product_agreement__afgangdato::VARCHAR,
  product_agreement__afgangselskabkode::VARCHAR,
  product_agreement__afgangtype::VARCHAR,
  product_agreement__bruttodaekningialtbeloeb::VARCHAR,
  product_agreement__forsident::VARCHAR,
  product_agreement__gruppenr::VARCHAR,
  product_agreement__helarligialtprm::VARCHAR,
  product_agreement__ikraftdato::VARCHAR,
  produc_agreement__insurancea_agreement_kind::VARCHAR,
  product_agreement__insuranceagreement_typename::VARCHAR,
  product_agreement__kafka_key::VARCHAR,
  product_agreement__kafka_offset::BIGINT,
  product_agreement__kafka_partition::VARCHAR,
  product_agreement__kafka_timestamp::BIGINT,
  product_agreement__kafka_topic::VARCHAR,
  product_agreement__komplementerlobenr::VARCHAR,
  product_agreement__meta_kafka_dts::VARCHAR,
  product_agreement__meta_source_dts::VARCHAR,
  product_agreement__minimumprm::VARCHAR,
  product_agreement__operation::VARCHAR,
  product_agreement__policebelobtype::VARCHAR,
  product_agreement__policebruttobelob::VARCHAR,
  product_agreement__policedekningtype::VARCHAR,
  product_agreement__policekategoritype::VARCHAR,
  product_agreement__policenettobelob::VARCHAR,
  product_agreement__policevariantident::VARCHAR,
  product_agreement__produktbetegnelsetype::VARCHAR,
  product_agreement__t1_1::VARCHAR,
  product_agreement__t2::VARCHAR,
  product_agreement__tilgangselskabkode::VARCHAR,
  product_agreement__tilgangtype::VARCHAR,
  product_agreement__modified_date::TIMESTAMP(6),
  product_agreement__record_loaded_at::TIMESTAMP,
  product_agreement__record_updated_at::TIMESTAMP(6),
  product_agreement__record_version::VARCHAR,
  product_agreement__record_valid_from::TIMESTAMP,
  product_agreement__record_valid_to::TIMESTAMP,
  product_agreement__is_current_record::BOOLEAN,
  @generate_invocation_id(agreement.bag__tosca__product_agreement) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM hooks
WHERE
  1 = 1 AND product_agreement__record_updated_at BETWEEN @start_dt AND @end_dt
