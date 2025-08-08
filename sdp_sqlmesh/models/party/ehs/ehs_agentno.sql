MODEL (
  name party.ehs_agentno,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key ARRAY[agentnr, oppdateringsdato],
    batch_size 30,
    lookback 7
  ),
  start '2022-07-01',
  cron '@daily',
  grain (
    id
  ),
  depends_on ARRAY[party.rhs_agentno],
  partitioned_by DAY(meta_load_dts),
  audits (
    DATA_COMPLETENESS_RAW(
      source := raw.dbo.raw_perun_ui_agent_deduplicated_prod_v2,
      target := party.ehs_agentno,
      days := '30',
      sorting_col := kafka_offset
    )
  )
);

@DEF(column_, ARRAY[agentnr, oppdateringsdato]);

WITH base AS (
  SELECT
    *
  FROM party.rhs_agentno
  WHERE
    DATE_PARSE(dato, '%d/%m/%y') > DATE_PARSE('08/04/25', '%d/%m/%y')
), base_format AS (
  SELECT
    selskapsnr,
    agentnr::INTEGER AS agentnr,
    dk::INTEGER AS dk,
    assurandor::INTEGER AS assurandor,
    status,
    nyttagentnr::INTEGER AS nyttagentnr,
    agentnavn,
    agenttype,
    orgnr,
    lojbonus,
    afnr,
    afkode,
    oppdateringskode,
    oppdateringsdato,
    ansattaf,
    hovedagentnr::INTEGER AS hovedagentnr,
    agentkategori,
    nlagentnr,
    memoid,
    dato AS transdato,
    sluttetdato AS tilkndato,
    tilkndato AS sluttetdato,
    kontonr,
    fadr1,
    fadr2,
    pnr,
    valuta,
    telefn,
    emailid,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    invocation_id,
    invocation_ts,
    meta_kafka_dts,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_load_dts,
    ROW_NUMBER() OVER (PARTITION BY @EACH(@column_, x -> x) ORDER BY kafka_offset DESC) AS rn
  FROM base
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) BETWEEN @start_dt AND @end_dt
)
SELECT
  *
FROM base_format
WHERE
  rn = 1
