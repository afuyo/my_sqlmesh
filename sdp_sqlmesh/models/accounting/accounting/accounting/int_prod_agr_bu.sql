/* fetches all product agreements (incl sqn/version) and their BU/SBU. */ /* only product agreements with risk-period startdate >= 20230101 are fetched. */ /* load as incremental by unique key,ie. merge, to ensure only type 1-relationships */
MODEL (
  name accounting.int_prod_agr_bu_edw,
  cron '@daily',
  kind VIEW
);

SELECT
  PROD_AGR_BK::VARCHAR AS PROD_AGR_BK,
  PROD_AGR_SQN_BK::VARCHAR AS PROD_AGR_SQN_BK,
  SQN_STARTDATE::TIMESTAMP(6) AS SQN_STARTDATE,
  SQN_ENDDATE::TIMESTAMP(6) AS SQN_ENDDATE,
  BU_BK::VARCHAR AS BU_BK,
  BU_NAME::VARCHAR AS BU_NAME,
  SBU_BK::VARCHAR AS SBU_BK,
  SBU_NAME::VARCHAR AS SBU_NAME,
  DWH_STARTDATE::TIMESTAMP(6) AS DWH_STARTDATE,
  COALESCE(
    LEAD(dwh_Startdate) OVER (PARTITION BY PROD_AGR_BK, PROD_AGR_SQN_BK, DWH_SRC ORDER BY dwh_Startdate ASC),
    DATE('9999-12-31')
  ) AS DWH_ENDDATE,
  WRITTEN_PREM_AMOUNT,
  CURR_TYPE,
  DWH_SRC
FROM accounting.int_prod_agr_bu_edw_tmp
