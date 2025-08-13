MODEL (
  name agreement.ehs__tosca__deduped__aktivitetskade_nogleenh,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key id,
    batch_size 30
  ),
  tags agreement_raw_ehs,
  start '2021-01-01',
  cron '@daily',
  depends_on ARRAY[agreement.ehs__tosca__deduped__aktivitetskade_nogleenh],
  description "Deduped Tosca aktivitetskade. We use the latest kafka offset to deduplicate records based on forsident, system, aktivitettype, and either t1 or the concatenation of sagsbehandlerdato and sagsbehandlertid."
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
    tekst_arr,
    operation,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    DATE_PARSE(t1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    TRY(DATE_PARSE(sagsbehandlerdato || sagsbehandlertid, '%Y%m%d%H%i%s%f')) AS sagsbehandler_ts,
    CONCAT_WS(
      '~',
      forsident,
      aktivitettype,
      COALESCE(t1, sagsbehandlerdato || sagsbehandlertid),
      system
    ) AS id,
    meta_kafka_dts
  FROM agreement.enr_AKTIVITETSKADE_AX
  WHERE
    1 = 1
    AND aktivitettype IN ('ADBE', 'AFGA', 'GENI', 'INKB', 'INKL', 'NYAS', 'NYTG', 'OMTE', 'PCSL', 'PPAK', 'PPAS', 'PPAT', 'PPAT', 'PÅM1', 'PÅM2', 'PÅM3', 'REST', 'RYK1', 'RYK2', 'RYK3', 'SKÆN', 'TABF', 'UDÆK', 'ÆGDP', 'ÆNRB', 'RUSV')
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
      FROM base AS dedup_at
      WHERE
        1 = 1
        AND dedup_at.forsident = dedup_sub.forsident
        AND dedup_at.system = dedup_sub.system
        AND dedup_at.aktivitettype = dedup_sub.aktivitettype
        AND COALESCE(dedup_at.t1, dedup_at.sagsbehandlerdato || dedup_at.sagsbehandlertid) = COALESCE(dedup_sub.t1, dedup_sub.sagsbehandlerdato || dedup_sub.sagsbehandlertid)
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
  sagsbehandler_ts::TIMESTAMP(6),
  aktivitetdato::VARCHAR,
  aktivitettype::VARCHAR,
  system::VARCHAR,
  t1::VARCHAR,
  t2::VARCHAR,
  nogleid::VARCHAR,
  noglevaerdi::VARCHAR,
  tekst_arr::ARRAY(VARCHAR),
  operation::VARCHAR,
  kafka_key::VARCHAR,
  kafka_offset::BIGINT,
  kafka_partition::INTEGER,
  kafka_timestamp::BIGINT,
  kafka_topic::VARCHAR,
  meta_kafka_dts::TIMESTAMP(6),
  meta_source_dts::TIMESTAMP(6),
  id::VARBINARY,
  invocation_id::VARCHAR,
  invocation_ts::TIMESTAMP(6)
FROM final
