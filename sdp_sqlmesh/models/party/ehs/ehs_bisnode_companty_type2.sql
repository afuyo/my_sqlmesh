MODEL (
  name party.ehs_bisnode_company_type2,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

WITH base AS (
  SELECT
    org_id,
    duns_nbr,
    comp_nme,
    empl_qty_indvid,
    lastchange,
    COALESCE(LAG(empl_qty_indvid) OVER (PARTITION BY org_id ORDER BY lastchange ASC), '0') AS change_flag
  FROM sdp.party.ehs_bisnode_company AS biscomp
  WHERE
    country = 'NO'
), base_filtered AS (
  SELECT
    *
  FROM base
  WHERE
    change_flag <> empl_qty_indvid
)
SELECT
  org_id,
  duns_nbr,
  comp_nme,
  empl_qty_indvid,
  lastchange,
  DATE(DATE_PARSE(lastchange, '%Y-%m-%d')) AS valid_from,
  COALESCE(
    DATE(
      DATE_PARSE(LEAD(lastchange) OVER (PARTITION BY org_id ORDER BY lastchange ASC), '%Y-%m-%d')
    ) - INTERVAL '1' DAY,
    DATE(DATE_PARSE('2200-01-01', '%Y-%m-%d'))
  ) AS valid_to
FROM base_filtered
