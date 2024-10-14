MODEL (
  name agreement.ehs_F036_CE_demo,
  kind FULL
);

WITH data AS (
  SELECT
    zb,
    hc,
    CE AS CE_json
  FROM iceberg.agreement.rhs_F036
  WHERE
    hc = '16048410265654993297'
), converted_map AS (
  /* Convert the JSON object into a map of key-value pairs */
  SELECT
    zb,
    hc,
    CAST(JSON_EXTRACT(CE_json, '$') AS MAP(VARCHAR, JSON)) AS CE_map /* Convert JSON to a map */
  FROM data
), unnested_json AS (
  /* Unnest the map keys and extract the values from the JSON objects */
  SELECT
    zb,
    hc,
    key AS index,
    JSON_EXTRACT_SCALAR(value, '$.CF') AS CF,
    JSON_EXTRACT_SCALAR(value, '$.CG') AS CG,
    JSON_EXTRACT_SCALAR(value, '$.CH') AS CH,
    JSON_EXTRACT_SCALAR(value, '$.CI') AS CI,
    JSON_EXTRACT_SCALAR(value, '$.CJ') AS CJ,
    JSON_EXTRACT_SCALAR(value, '$.A1') AS A1,
    JSON_EXTRACT_SCALAR(value, '$.B5') AS B5
  FROM converted_map
  CROSS JOIN UNNEST(MAP_KEYS(CE_map), MAP_VALUES(CE_map)) AS t(key, value) /* Unnest map keys and values */
)
SELECT
  zb AS "FORS-IDENT",
  hc AS "POLICE-VARIANT-IDENT",
  CF AS "RABAT-TILLÆG-TYPE",
  CG AS "RABAT-PCT",
  CH AS "RABAT-KR",
  CI AS "TILLÆG-PCT",
  CJ AS "TILLÆG-KR",
  A1 AS "RABAT-TILLÆG-DÆKNING-TYPE",
  B5 AS "RABAT-TILLÆG-KATEGORI-TYPE",
  index
FROM unnested_json
