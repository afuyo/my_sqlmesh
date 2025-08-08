AUDIT (
  name data_completeness,
  blocking FALSE
);

WITH ids_updated_today AS (
  SELECT DISTINCT
    id
  FROM @source
  WHERE
    DATE(kafka_timestamp) = CURRENT_DATE
), source_records AS (
  SELECT
    id,
    kafka_offset,
    kafka_timestamp,
    txmetasource,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY kafka_offset DESC) AS rn
  FROM @source
  WHERE
    kafka_timestamp >= CURRENT_DATE - INTERVAL @days DAY
    AND NOT id IN (
      SELECT
        id
      FROM ids_updated_today
    )
    AND NOT txmetasource IN ('CVR', 'WINSUREAFFINITY', 'SOL', 'MOTOR')
    AND @filter
), latest_source_records AS (
  SELECT
    *
  FROM source_records
  WHERE
    rn = 1
), processed_records AS (
  SELECT
    id,
    kafka_offset,
    kafka_timestamp
  FROM @target
  WHERE
    kafka_timestamp >= CURRENT_DATE - INTERVAL @days DAY
)
SELECT
  s.txmetasource,
  COUNT(1)
FROM latest_source_records AS s
LEFT JOIN processed_records AS p
  ON s.id = p.id AND s.kafka_offset = p.kafka_offset
WHERE
  p.id IS NULL
GROUP BY
  s.txmetasource
