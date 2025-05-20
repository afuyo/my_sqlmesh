MODEL (
  name agreement.ehs__tosca__deduped__poli,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key (_hook__policy)
  ) /* batch_size 10 */,
  tags agreement_ehs,
  start '2021-01-01',
  cron '@daily',
  description "see agreement.ehs__tosca__deduped__policy for more details"
);

WITH base AS (
  SELECT
    afgangdato,
    afgangselskabkode,
    afgangtype,
    bruttodaekningialtbeloeb,
    forsident,
    gruppenr,
    helarligialtprm,
    ikraftdato,
    insuranceagreement_typename,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    komplementerlobenr,
    meta_kafka_dts,
    meta_source_dts,
    minimumprm,
    operation,
    policebelobtype,
    policebruttobelob,
    policedekningtype,
    policekategoritype,
    policenettobelob,
    policevariantident,
    produktbetegnelsetype,
    t1_1,
    t2,
    tilgangselskabkode,
    tilgangtype,
    CONCAT_WS('~', 'tosca|', policedekningtype, policevariantident, t1_1) AS _hook__policy
  FROM agreement.enr_tosca_policy_all
  WHERE
    1 = 1
    AND NOT policedekningtype IS NULL
    AND NOT ikraftdato IS NULL
    AND policebelobtype = 'PRMD'
    AND NOT policevariantident IS NULL
    AND policekategoritype = 'PRIV'
    AND insuranceagreement_typename IN ('POLICY', 'POLICY_H')
), dedup AS (
  SELECT
    *
  FROM base AS dedup_sub
  WHERE
    1 = 1
    AND DATE_TRUNC('SECOND', meta_kafka_dts) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
    AND kafka_offset = (
      SELECT
        MAX(kafka_offset)
      FROM agreement.enr_tosca_policy_all AS dedup_at
      WHERE
        1 = 1
        AND DATE_TRUNC('SECOND', meta_kafka_dts) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
        AND NOT dedup_at.policedekningtype IS NULL
        AND NOT dedup_at.ikraftdato IS NULL
        AND dedup_at.policebelobtype = 'PRMD'
        AND NOT dedup_at.policevariantident IS NULL
        AND dedup_at.policekategoritype = 'PRIV'
        AND insuranceagreement_typename IN ('POLICY', 'POLICY_H')
        AND dedup_sub.policevariantident = dedup_at.policevariantident
        AND dedup_sub.t1_1 = dedup_at.t1_1
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(ehs__tosca__dedup__policy) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
  WHERE
    1 = 1
)
SELECT
  _hook__policy::VARCHAR,
  afgangdato::VARCHAR,
  afgangselskabkode::VARCHAR,
  afgangtype::VARCHAR,
  bruttodaekningialtbeloeb::VARCHAR,
  forsident::VARCHAR,
  gruppenr::VARCHAR,
  helarligialtprm::VARCHAR,
  ikraftdato::VARCHAR,
  insuranceagreement_typename::VARCHAR,
  invocation_id::VARCHAR,
  invocation_ts::TIMESTAMP(6),
  kafka_key::VARCHAR,
  kafka_offset::BIGINT,
  kafka_partition::INTEGER,
  kafka_timestamp::BIGINT,
  kafka_topic::VARCHAR,
  komplementerlobenr::VARCHAR,
  meta_kafka_dts::TIMESTAMP(6),
  meta_source_dts::TIMESTAMP(6),
  minimumprm::VARCHAR,
  operation::VARCHAR,
  policebelobtype::VARCHAR,
  policebruttobelob::VARCHAR,
  policedekningtype::VARCHAR,
  policekategoritype::VARCHAR,
  policenettobelob::VARCHAR,
  policevariantident::VARCHAR,
  produktbetegnelsetype::VARCHAR,
  t1_1::VARCHAR,
  t2::VARCHAR,
  tilgangselskabkode::VARCHAR,
  tilgangtype::VARCHAR
FROM final
WHERE
  1 = 1
  AND DATE_TRUNC('SECOND', meta_kafka_dts) BETWEEN DATE_TRUNC('SECOND', @start_dt) AND DATE_TRUNC('SECOND', @end_dt)
