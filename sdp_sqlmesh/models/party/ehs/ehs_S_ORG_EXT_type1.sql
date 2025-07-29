MODEL (
  name party.ehs_S_ORG_EXT_type1,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key ARRAY[row_id],
    batch_size 10
  ),
  start '2024-01-01',
  cron '@daily',
  grain (
    ARRAY[row_id]
  ),
  partitioned_by DAY(meta_load_dts)
);

@DEF(column_, ARRAY[row_id]);

WITH CTE AS (
  SELECT
    *,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_load_dts,
    ROW_NUMBER() OVER (PARTITION BY @EACH(@column_, x -> x) ORDER BY kafka_offset DESC) AS rn
  FROM party.rhs_S_ORG_EXT
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) BETWEEN @start_dt AND @end_dt
)
SELECT
  *
FROM CTE
WHERE
  rn = 1
