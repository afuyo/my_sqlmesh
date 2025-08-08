AUDIT (
  name data_completeness_raw,
  blocking FALSE
);

WITH ids_updated_today AS (
  SELECT DISTINCT
    kafka_key
  FROM @source
  WHERE
    DATE(FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6)) = CURRENT_DATE
), source_records AS (
  SELECT
    kafka_key,
    kafka_offset,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS kafka_timestamp,
    ROW_NUMBER() OVER (PARTITION BY kafka_key ORDER BY @sorting_col DESC) AS rn
  FROM @source
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) >= CURRENT_DATE - INTERVAL @days DAY
    AND NOT kafka_key IN (
      SELECT
        kafka_key
      FROM ids_updated_today
    )
), latest_source_records AS (
  SELECT
    *
  FROM source_records
  WHERE
    rn = 1
), processed_records AS (
  SELECT
    kafka_key,
    kafka_offset,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS kafka_timestamp
  FROM @target
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) >= CURRENT_DATE - INTERVAL @days DAY
)
SELECT
  *
FROM latest_source_records AS s
LEFT JOIN processed_records AS p
  ON s.kafka_key = p.kafka_key AND s.kafka_offset = p.kafka_offset
WHERE
  p.kafka_key IS NULL
