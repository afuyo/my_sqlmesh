MODEL (
  name agreement.rhs_successfactors_deduplicated_empjob,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_kafka_dts,
    batch_size 90
  ),
  start '2021-01-01',
  cron '@daily',
  partitioned_by DAY(meta_kafka_dts)
);

@DEF(kafka_topic, 'raw.perun.ui-successfactors-deduplicated-empjob');

@DEF(payload, 'root');

@DEF(headers, 'headers');

WITH base AS (
  SELECT
    @unpack_raw_record_plain(@kafka_topic, @payload),
    kafka_key, /* @unpack_raw_record(@kafka_topic,@headers), */
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic
  FROM raw.dbo.raw_perun_ui_successfactors_deduplicated_empjob
  WHERE
    kafka_topic = @kafka_topic
), final AS (
  SELECT
    *,
    @generate_invocation_id(raw.perun.ui - successfactors - deduplicated - empjob) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts,
    FROM_UNIXTIME(kafka_timestamp / 1000.0)::TIMESTAMP(6) AS meta_kafka_dts
  FROM base
)
SELECT
  *
FROM final
WHERE
  meta_kafka_dts BETWEEN @start_dt AND @end_dt
