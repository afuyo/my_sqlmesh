/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_category,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
  category_id,
  category_name,
  category_typeName,
  category_description,
  category_txTypeCode,
  category_txMetaSourceEventTime,
  category_txMetaSourceKey,
  category_txmetachange,
  categorymembership_category_includingcategoryid,
  categorymembership_creationdatetime,
  categorymembership_id,
  categorymembership_productspecification_categorizedsubjectid,
  categorymembership_txmetachange,
  GREATEST(
    COALESCE(cm.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(c.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(sales_affinity.int_category) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.claim.enr_categorymembership AS cm
LEFT JOIN sdp.claim.enr_category AS c
  ON cm.categorymembership_category_includingcategoryid = c.category_id
WHERE
  categorymembership_txmetasource = 'GWAFF'
