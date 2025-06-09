/* This file is manually added by Pernilla Irevång may 21st-25 */
MODEL (
  name sales_affinity.int_category,
  kind VIEW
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
  categorymembership_txmetachange
FROM sdp.claim.enr_categorymembership AS cm
LEFT JOIN sdp.claim.enr_category AS c
  ON cm.categorymembership_category_includingcategoryid = c.category_id
WHERE
  categorymembership_txmetasource = 'GWAFF'
