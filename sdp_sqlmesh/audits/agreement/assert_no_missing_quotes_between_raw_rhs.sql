AUDIT (
  name assert_no_missing_quotes_between_raw_rhs,
  blocking FALSE
);

WITH base AS (
  SELECT
    JSON_EXTRACT_SCALAR(data, '$.AB') AS left_aktivitetnr,
    SUBSTRING(JSON_EXTRACT_SCALAR(data, '$.AG'), 1, 4) AS aktivitetdato_aar,
    kafka_timestamp
  FROM raw.dbo.raw_eir_tosca_v16_f028
  WHERE
    SUBSTRING(JSON_EXTRACT_SCALAR(data, '$.AG'), 1, 4) IN ('2025', '2024')
    AND JSON_EXTRACT_SCALAR(data, '$.AF') = 'BEDA'
), "right" AS (
  SELECT
    a.ab AS right_aktivitetnr
  FROM sdp.agreement.rhs_f028 AS a
  WHERE
    1 = 1 AND SUBSTRING(ag, 1, 4) IN ('2025', '2024') AND af = 'BEDA'
)
SELECT
  left_aktivitetnr,
  aktivitetdato_aar,
  kafka_timestamp,
  right_aktivitetnr
FROM base
LEFT JOIN "right"
  ON base.left_aktivitetnr = "right".right_aktivitetnr
WHERE
  right_aktivitetnr IS NULL
