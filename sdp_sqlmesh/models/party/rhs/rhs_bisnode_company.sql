MODEL (
  name party.rhs_bisnode_company,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_kafka_dts,
    batch_size 10,
    lookback 7
  ),
  start '2021-06-01',
  cron '@daily',
  partitioned_by DAY(meta_kafka_dts)
);

@DEF(kafka_topic, 'raw.sun.bisnode-file-data-company');

/* @DEF(payload, 'data'); */ /* @DEF(headers, 'headers'); */
WITH base AS (
  SELECT
    *
  FROM raw.dbo.raw_sun_bisnode_file_data_company
  WHERE
    kafka_topic = @kafka_topic
), final AS (
  SELECT
    *,
    @generate_invocation_id(raw.sun.bisnode - file - data - company) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_kafka_dts
  FROM base
)
SELECT
  *
FROM final
WHERE
  meta_kafka_dts BETWEEN @start_dt AND @end_dt
