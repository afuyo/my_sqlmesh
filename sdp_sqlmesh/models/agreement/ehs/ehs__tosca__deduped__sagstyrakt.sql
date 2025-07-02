MODEL (
  name agreement.ehs__tosca__deduped__sagstyrakt,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key (aktivitetnr, t1_1),
    batch_size 30
  ),
  tags agreement_raw_ehs,
  start '2021-01-01',
  cron '@daily',
  depends_on ARRAY[agreement.ehs__tosca__deduped__sagstyrakt],
  description "Deduped Tosca sagstyrakt"
);

WITH activities AS (
  SELECT
    aktivitettype,
    aktivitetdato,
    systemid,
    opretdato,
    oprettid,
    opretid,
    aktivitetbeskrivelse,
    aktivitetnr,
    t1_1,
    t2,
    operation,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    meta_kafka_dts,
    MAX(CASE WHEN soegenoegleid = 'EDI' THEN soegenoeglevaerdi END) AS edi,
    MAX(CASE WHEN soegenoegleid = 'FORS' THEN soegenoeglevaerdi END) AS fors,
    MAX(CASE WHEN soegenoegleid = 'VAID' THEN soegenoeglevaerdi END) AS vaid,
    MAX(CASE WHEN soegenoegleid = 'USKA' THEN soegenoeglevaerdi END) AS uska,
    MAX(CASE WHEN soegenoegleid = 'MFEN' THEN soegenoeglevaerdi END) AS mfen,
    MAX(CASE WHEN soegenoegleid = 'FFNR' THEN soegenoeglevaerdi END) AS ffnr,
    MAX(CASE WHEN soegenoegleid = 'FLOW' THEN soegenoeglevaerdi END) AS flow
  FROM agreement.enr_sagstyrakt_bu
  WHERE
    1 = 1
    AND soegenoegleid IN ('VAID', 'FORS', 'EDI', 'USKA', 'MFEN', 'FFNR', 'FLOW')
    AND NOT t1_1 IS NULL
    AND aktivitettype IN ('BEDA', 'BSAÆ', 'BSAF', 'BSKA', 'BSTB', 'TIDA', 'DIGR', 'GRBA', 'BSFE', 'MIDO', 'MIDF', 'LØUX', 'LØRØ', 'LØGU', 'LØGR', 'LØIN', 'SAFO', 'BSVA', 'TAKS', 'TAKR', 'ÆBBR', 'BSKF', 'PMAF', 'PMTI', 'BSTI', 'SKFO', 'FTAK', 'EMMO', 'RGSL', 'EMAI', 'ADBE', 'OPSI', 'OPSM', 'OPSW', 'SKFV', 'TSUA', 'TSFE', 'TSAT', 'TSKA', 'TSKI', 'TSMU', 'TSVA', 'TSÆN', 'SAPT', 'TIPR', 'TIAC', 'FUOP','WINB')
  GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17
), base AS (
  SELECT
    aktivitetbeskrivelse,
    aktivitetdato,
    systemid,
    aktivitetnr,
    aktivitettype,
    edi,
    ffnr,
    flow,
    fors,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    meta_kafka_dts,
    mfen,
    operation,
    opretdato,
    opretid,
    oprettid,
    t1_1,
    t2,
    uska,
    vaid,
    DATE_PARSE(t1_1, '%Y%m%d%H%i%s%f') AS meta_source_dts,
    @gen_surrogate_key(ARRAY[aktivitetnr, t1_1]) AS id
  FROM activities
  WHERE
    1 = 1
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
        1 = 1 AND dedup_at.aktivitetnr = dedup_sub.aktivitetnr
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(agreement.ehs_tosca_sagstyrakt_combined) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
)
SELECT
  aktivitetbeskrivelse::VARCHAR,
  aktivitetdato::VARCHAR,
  systemid::VARCHAR,
  aktivitetnr::VARCHAR,
  aktivitettype::VARCHAR,
  edi::VARCHAR,
  ffnr::VARCHAR,
  fors::VARCHAR,
  flow::VARCHAR,
  kafka_key::VARCHAR,
  kafka_offset::BIGINT,
  kafka_partition::INTEGER,
  kafka_timestamp::BIGINT,
  kafka_topic::VARCHAR,
  meta_kafka_dts::TIMESTAMP(6),
  mfen::VARCHAR,
  operation::VARCHAR,
  opretdato::VARCHAR,
  opretid::VARCHAR,
  oprettid::VARCHAR,
  t1_1::VARCHAR,
  t2::VARCHAR,
  uska::VARCHAR,
  vaid::VARCHAR,
  meta_source_dts::TIMESTAMP(6),
  id::BIGINT,
  invocation_id::VARCHAR,
  invocation_ts::TIMESTAMP(6)
FROM final
