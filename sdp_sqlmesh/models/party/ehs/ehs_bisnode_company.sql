MODEL (
  name party.ehs_bisnode_company,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key ARRAY[externalcode],
    lookback 7
  ),
  start '1970-01-01',
  cron '@daily',
  grain (
    externalcode
  ),
  partitioned_by DAY(meta_load_dts)
);

/* @DEF(filter_, NOT typename IN ('MASTER')); */
@DEF(column_, ARRAY[org_id, duns_nbr, comp_nme, empl_qty_indvid, lastchange]);

WITH base AS (
  SELECT
    *,
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) AS meta_load_dts,
    ROW_NUMBER() OVER (PARTITION BY @EACH(@column_, x -> x) ORDER BY kafka_offset DESC) AS rn
  FROM party.rhs_bisnode_company
  WHERE
    FROM_UNIXTIME(kafka_timestamp / 1000)::TIMESTAMP(6) BETWEEN @start_dt AND @end_dt
)
SELECT
  *
FROM base
WHERE
  rn = 1
