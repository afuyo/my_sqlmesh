/* This file is manually added by Pernilla Irevång may-25 */
MODEL (
  name sales_affinity.int_postaladdress_country,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT DISTINCT
  postaladdress_id,
  postaladdress_unstructuredAddress,
  postaladdress_country_postalcountryid,
  postaladdress_txmetachange,
  postaladdress_txmetasource,
  country_id,
  country_name,
  country_txmetachange,
  pa.meta_load_dts AS meta_load_dts,
  @generate_invocation_id(party.enr_postaladdress) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.party.enr_postaladdress AS pa
INNER JOIN sdp.party.enr_country AS c
  ON pa.postaladdress_country_postalcountryid = c.country_id
WHERE
  postaladdress_txmetachange = 'UpsertReplace'
  AND postaladdress_txmetasource = 'GWAFF'
  AND country_txmetachange = 'UpsertReplace'
  AND country_txmetasource = 'GWAFF'
