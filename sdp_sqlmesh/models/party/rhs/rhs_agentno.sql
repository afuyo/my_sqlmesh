MODEL (
  name party.rhs_agentno,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_kafka_dts,
    batch_size 10
  ),
  start '2022-07-01',
  cron '@daily',
  partitioned_by DAY(meta_kafka_dts)
);

@DEF(kafka_topic, 'raw.perun.ui-agent-deduplicated-prod');

/* @DEF(payload, 'data'); */ /* @DEF(headers, 'headers'); */
WITH base AS (
  SELECT
    agent,
    CASE WHEN SUBSTRING(agent, 1, 2) = '' THEN NULL ELSE SUBSTRING(agent, 1, 2) END AS selskapsnr,
    CASE WHEN SUBSTRING(agent, 3, 7) = '' THEN NULL ELSE SUBSTRING(agent, 3, 7) END AS agentnr,
    CASE WHEN SUBSTRING(agent, 10, 3) = '' THEN NULL ELSE SUBSTRING(agent, 10, 3) END AS dk,
    CASE WHEN SUBSTRING(agent, 13, 5) = '' THEN NULL ELSE SUBSTRING(agent, 13, 5) END AS assurandor,
    CASE WHEN SUBSTRING(agent, 18, 1) = '' THEN NULL ELSE SUBSTRING(agent, 18, 1) END AS status,
    CASE WHEN SUBSTRING(agent, 19, 5) = '' THEN NULL ELSE SUBSTRING(agent, 19, 5) END AS nyttagentnr,
    CASE WHEN SUBSTRING(agent, 24, 30) = '' THEN NULL ELSE SUBSTRING(agent, 24, 30) END AS agentnavn,
    CASE WHEN SUBSTRING(agent, 54, 2) = '' THEN NULL ELSE SUBSTRING(agent, 54, 2) END AS agenttype,
    CASE WHEN SUBSTRING(agent, 56, 11) = '' THEN NULL ELSE SUBSTRING(agent, 56, 11) END AS orgnr,
    CASE WHEN SUBSTRING(agent, 67, 1) = '' THEN NULL ELSE SUBSTRING(agent, 67, 1) END AS lojbonus,
    CASE WHEN SUBSTRING(agent, 68, 3) = '' THEN NULL ELSE SUBSTRING(agent, 68, 3) END AS afnr,
    CASE WHEN SUBSTRING(agent, 71, 1) = '' THEN NULL ELSE SUBSTRING(agent, 71, 1) END AS afkode,
    CASE WHEN SUBSTRING(agent, 72, 1) = '' THEN NULL ELSE SUBSTRING(agent, 72, 1) END AS oppdateringskode,
    CASE WHEN SUBSTRING(agent, 73, 6) = '' THEN NULL ELSE SUBSTRING(agent, 73, 6) END AS oppdateringsdato,
    CASE WHEN SUBSTRING(agent, 79, 1) = '' THEN NULL ELSE SUBSTRING(agent, 79, 1) END AS ansattaf,
    CASE WHEN SUBSTRING(agent, 80, 5) = '' THEN NULL ELSE SUBSTRING(agent, 80, 5) END AS hovedagentnr,
    CASE WHEN SUBSTRING(agent, 85, 2) = '' THEN NULL ELSE SUBSTRING(agent, 85, 2) END AS agentkategori,
    CASE WHEN SUBSTRING(agent, 87, 5) = '' THEN NULL ELSE SUBSTRING(agent, 87, 5) END AS nlagentnr,
    CASE WHEN SUBSTRING(agent, 92, 9) = '' THEN NULL ELSE SUBSTRING(agent, 92, 9) END AS memoid,
    date AS transdato,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic
  FROM raw.dbo.raw_perun_ui_agent_deduplicated_prod
  WHERE
    kafka_topic = @kafka_topic
), final AS (
  SELECT
    *,
    @generate_invocation_id(raw.perun.ui - agent - deduplicated - prod) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_kafka_dts
  FROM base
)
SELECT
  *
FROM final
WHERE
  meta_kafka_dts BETWEEN @start_dt AND @end_dt
