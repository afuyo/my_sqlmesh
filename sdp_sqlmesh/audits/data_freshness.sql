AUDIT (
  name data_freshness,
  blocking FALSE
);

SELECT
  'No recent data found' AS error_message
FROM (
  SELECT
    COUNT(*) AS row_count
  FROM @this_model
  WHERE
    @column > (
      CURRENT_TIMESTAMP::TIMESTAMP - INTERVAL @threshold DAY
    )::VARCHAR
) AS counts
WHERE
  row_count = 0
