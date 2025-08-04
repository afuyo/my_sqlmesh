MODEL (
  name party.rhs_agentno,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_kafka_dts,
    batch_size 10,
    lookback 7
  ),
  start '2022-07-01',
  cron '@daily',
  partitioned_by DAY(meta_kafka_dts)
);

@DEF(kafka_topic, 'raw.perun.ui-agent-deduplicated-prod-v2');

/* @DEF(payload, 'data'); */ /* @DEF(headers, 'headers'); */
WITH base AS (
  SELECT
    *
  FROM raw.dbo.raw_perun_ui_agent_deduplicated_prod_v2
  WHERE
    kafka_topic = @kafka_topic
), final AS (
  SELECT
    *,
    @generate_invocation_id(raw.perun.ui - agent - deduplicated - prod - v2) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_kafka_dts
  FROM base
)
SELECT
  *
FROM final
WHERE
  meta_kafka_dts BETWEEN @start_dt AND @end_dt
