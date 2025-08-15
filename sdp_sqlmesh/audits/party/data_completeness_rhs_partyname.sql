AUDIT (
  name data_completeness_rhs_partyname,
  blocking FALSE,
  standalone TRUE
);

WITH ids_updated_today AS (
  SELECT DISTINCT
    id
  FROM shared_source_layer.t360_2519.partyname
  WHERE
    DATE(kafka_timestamp) = CURRENT_DATE
), source_records AS (
  SELECT
    id,
    kafka_offset,
    kafka_timestamp,
    txmetasource,
    ROW_NUMBER() OVER (PARTITION BY id ORDER BY kafka_offset DESC) AS rn
  FROM shared_source_layer.t360_2519.partyname
  WHERE
    kafka_timestamp >= CURRENT_DATE - INTERVAL 30 DAY
    AND NOT id IN (
      SELECT
        id
      FROM ids_updated_today
    )
    AND txmetasource IN ('PMS')
    AND (
      txmetasource IN ('SUCCESSFACTOR', 'BISNODE', 'FKS', 'CVR', 'PMS', 'KN', 'GWAFF', 'GWNO', 'GWDK')
      AND NOT id IN ('CVR.Enhedsnummer:4006202323', 'CVR.Enhedsnummer:4000481588', 'CVR.Enhedsnummer:4003972035', 'CVR.Enhedsnummer:4003934505', 'CVR.Enhedsnummer:4006188261', 'CVR.Enhedsnummer:4006450744')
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
  FROM party.rhs_partyname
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
