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
  FROM sdp.party__bisnode_add_data.rhs_bisnode_company AS biscomp
  where country='NO'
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
  coalesce(date(date_parse(lead(lastchange) over (partition by org_id order by lastchange asc), '%Y-%m-%d')) - interval '1' day, date(date_parse('2200-01-01','%Y-%m-%d'))) AS valid_to
FROM base_filtered
