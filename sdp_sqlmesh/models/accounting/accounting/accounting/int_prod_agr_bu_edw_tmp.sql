/* fetches all product agreements (incl sqn/version) and their BU/SBU. */ /* only product agreements with risk-period startdate >= 20230101 are fetched. */ /* load as incremental by unique key,ie. merge, to ensure only type 1-relationships */
MODEL (
  name accounting.int_prod_agr_bu_edw_tmp,
  cron '@daily',
  start '1900-01-01',
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column DWH_STARTDATE,
    batch_size 360
  ),
  partitioned_by DAY(DWH_STARTDATE)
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
  WRITTEN_PREM_AMOUNT,
  CURR_TYPE,
  DWH_SRC
FROM oracle.tv_dm_bus.SDP_PROD_AGR_BU
WHERE
  DWH_SRC <> 'TR'
