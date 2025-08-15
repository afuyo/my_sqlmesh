AUDIT (
  name data_completeness_rhs_partyroleinagreement,
  blocking FALSE,
  standalone TRUE
);

WITH ids_updated_today AS (
  SELECT DISTINCT
    id
  FROM shared_source_layer.t360_2519.partyroleinagreement
  WHERE
    DATE(kafka_timestamp) = CURRENT_DATE
), source_records AS (
  SELECT
    id,
    kafka_offset,
    kafka_timestamp,
    txmetasource,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY kafka_offset DESC) AS rn
  FROM shared_source_layer.t360_2519.partyroleinagreement
  WHERE
    kafka_timestamp >= CURRENT_DATE - INTERVAL 30 DAY
    AND NOT id IN (
      SELECT
        id
      FROM ids_updated_today
    )
    AND txmetasource IN ('PMS')
    AND (
      txmetasource IN ('SUCCESSFACTOR', 'BISNODE', 'FKS', 'GWAFF', 'CVR', 'PMS')
    )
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
  FROM party.rhs_partyroleinagreement
  WHERE
    kafka_timestamp >= CURRENT_DATE - INTERVAL 30 DAY
)
SELECT
  *
FROM latest_source_records AS s
LEFT JOIN processed_records AS p
  ON s.id = p.id AND s.kafka_offset = p.kafka_offset
WHERE
  p.id IS NULL
