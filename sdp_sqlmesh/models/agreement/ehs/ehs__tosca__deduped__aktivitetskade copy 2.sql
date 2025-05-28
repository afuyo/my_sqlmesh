MODEL (
  name agreement.ehs__tosca__deduped__aktivitetskade2,
  kind FULL,
  tags agreement_raw_ehs,
  start '2021-01-01',
  cron '@daily',
  depends_on ARRAY[agreement.ehs__tosca__deduped__aktivitetskade],
  description "Deduped Tosca aktivitetskade"
);

WITH base AS (
  SELECT
    forsident,
    sagsbehandler,
    sagsbehandlerdato,
    sagsbehandlertid,
    aktivitetdato,
    aktivitettype,
    system,
    t1,
    t2,
    nogleid,
    noglevaerdi,
    operation,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    DATE_PARSE(t1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    @gen_surrogate_key(ARRAY[forsident, system, aktivitettype, t1]) AS id,
    meta_kafka_dts
  FROM agreement.enr_AKTIVITETSKADE_AX
  WHERE
    1 = 1
    AND /*  forsident in ('6800009253453','7800000251581') */ aktivitettype IN ('RYK1', 'RYK2', 'AFGA')
    AND nogleid IN ('UNDEF', 'VAID')
    AND sagsbehandlerdato > '20210101'
), dedup AS (
  SELECT
    *
  FROM base AS dedup_sub
  WHERE
    1 = 1
    AND kafka_offset = (
      SELECT
        MAX(kafka_offset)
      FROM agreement.enr_AKTIVITETSKADE_AX AS dedup_at
      WHERE
        1 = 1
        AND /*  forsident in ('6800009253453','7800000251581') */ aktivitettype IN ('RYK1', 'RYK2', 'AFGA')
        AND nogleid IN ('UNDEF', 'VAID')
        AND sagsbehandlerdato > '20210101'
        AND dedup_at.forsident = dedup_sub.forsident
        AND /* AND dedup_at.nogleid = dedup_sub.nogleid */ dedup_at.system = dedup_sub.system
        AND dedup_at.aktivitettype = dedup_sub.aktivitettype
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(agreement.ehs__tosca__deduped__aktivitetskade) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
)
SELECT
  forsident::VARCHAR,
  sagsbehandler::VARCHAR,
  sagsbehandlerdato::VARCHAR,
  sagsbehandlertid::VARCHAR,
  aktivitetdato::VARCHAR,
  aktivitettype::VARCHAR,
  system::VARCHAR,
  t1::VARCHAR,
  t2::VARCHAR,
  nogleid::VARCHAR,
  noglevaerdi::VARCHAR,
  operation::VARCHAR,
  kafka_key::VARCHAR,
  kafka_offset::BIGINT,
  kafka_partition::INTEGER,
  kafka_timestamp::BIGINT,
  kafka_topic::VARCHAR,
  meta_kafka_dts::TIMESTAMP(6),
  meta_source_dts::TIMESTAMP(6),
  id::BIGINT,
  invocation_id::VARCHAR,
  invocation_ts::TIMESTAMP(6)
FROM final
