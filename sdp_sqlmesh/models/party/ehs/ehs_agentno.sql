MODEL (
  name party.ehs_agentno,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key ARRAY[agentnr, oppdateringsdato],
    batch_size 30
  ),
  start '2022-07-01',
  cron '@daily',
  grain (
    id
  ),
  depends_on ARRAY[party.rhs_agentno],
  partitioned_by DAY(meta_load_dts)
);

/* @DEF(filter_, NOT typename IN ('MASTER')); */
@DEF(column_, ARRAY[agentnr, oppdateringsdato]);

WITH base AS (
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
    transdato,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    invocation_id,
    invocation_ts,
    meta_kafka_dts,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_load_dts
  FROM party.rhs_agentno AS dedup_sub
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) BETWEEN @start_dt AND @end_dt
    AND /* AND @filter_ */ dedup_sub.kafka_offset = (
      SELECT
        MAX(kafka_offset) AS kafka_offset
      FROM party.rhs_agentno AS dedup_at
      WHERE
        FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) BETWEEN @start_dt AND @end_dt
        AND @generate_dedup_where_clause(@column_)
      GROUP BY
        @EACH(@column_, x -> x)
    )
)
SELECT
  base.*
/* @generate_invocation_id(insuranceagreement) AS invocation_id, */ /* @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts */
FROM base
