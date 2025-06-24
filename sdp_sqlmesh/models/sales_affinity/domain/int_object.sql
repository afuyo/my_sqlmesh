/* This file is manually added by Pernilla Irevång June 12th-25 */
MODEL (
  name sales_affinity.int_object,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH configuredproduct AS (
  SELECT
    coveragespecification_id,
    coveragespecification_name,
    coveragespecification_productcode,
    coveragespecification_txtypecode,
    coveragespecification_txmetachange,
    coveragespecification_txmetasource,
    productassociation_id,
    productassociation_productspecification_associatedproductspecificationbaseid,
    productassociation_coveragespecification_associatedproductspecificationbaseid,
    productassociation_productspecification_includingproductspecificationbaseid,
    productassociation_txmetachange,
    productassociation_txmetasource,
    productspecification_marketableperiodstart,
    productspecification_marketableperiodstartlocal,
    productspecification_marketableperiodend,
    productspecification_name,
    productspecification_txtypecode,
    productspecification_version,
    productspecification_id,
    productspecification_kindofelementname,
    productspecification_productcode,
    productspecification_txmetachange,
    productspecification_txmetasource,
    cs.meta_load_dts
  FROM sdp.agreement.enr_coveragespecification AS cs
  LEFT JOIN sdp.sales_affinity.int_prodass_prodspec AS paps
    ON cs.coveragespecification_id = paps.productassociation_coveragespecification_associatedproductspecificationbaseid
  WHERE
    productspecification_kindofelementname = 'Configured Product'
), product AS (
  SELECT
    productassociation_id AS product_productassociation_id,
    productassociation_productspecification_associatedproductspecificationbaseid AS product_productassociation_productspecification_associatedproductspecificationbaseid,
    productassociation_coveragespecification_associatedproductspecificationbaseid AS product_productassociation_coveragespecification_associatedproductspecificationbaseid,
    productassociation_productspecification_includingproductspecificationbaseid AS product_productassociation_productspecification_includingproductspecificationbaseid,
    productassociation_txmetachange AS product_productassociation_txmetachange,
    productassociation_txmetasource AS product_productassociation_txmetasource,
    productspecification_marketableperiodstart AS product_productspecification_marketableperiodstart,
    productspecification_marketableperiodstartlocal AS product_productspecification_marketableperiodstartlocal,
    productspecification_marketableperiodend AS product_productspecification_marketableperiodend,
    productspecification_name AS product_productspecification_name,
    productspecification_txtypecode AS product_productspecification_txtypecode,
    productspecification_version AS product_productspecification_version,
    productspecification_id AS product_productspecification_id,
    productspecification_kindofelementname AS product_productspecification_kindofelementname,
    productspecification_productcode AS product_productspecification_productcode,
    productspecification_txmetachange AS product_productspecification_txmetachange,
    productspecification_txmetasource AS product_productspecification_txmetasource,
    meta_load_dts
  FROM sdp.sales_affinity.int_prodass_prodspec AS product
  WHERE
    productspecification_kindofelementname = 'Product'
), productgroup AS (
  SELECT
    productassociation_id AS productgroup_productassociation_id,
    productassociation_productspecification_associatedproductspecificationbaseid AS productgroup_productassociation_productspecification_associatedproductspecificationbaseid,
    productassociation_coveragespecification_associatedproductspecificationbaseid AS productgroup_productassociation_coveragespecification_associatedproductspecificationbaseid,
    productassociation_productspecification_includingproductspecificationbaseid AS productgroup_productassociation_productspecification_includingproductspecificationbaseid,
    productassociation_txmetachange AS productgroup_productassociation_txmetachange,
    productassociation_txmetasource AS productgroup_productassociation_txmetasource,
    productspecification_marketableperiodstart AS productgroup_productspecification_marketableperiodstart,
    productspecification_marketableperiodstartlocal AS productgroup_productspecification_marketableperiodstartlocal,
    productspecification_marketableperiodend AS productgroup_productspecification_marketableperiodend,
    productspecification_name AS productgroup_productspecification_name,
    productspecification_txtypecode AS productgroup_productspecification_txtypecode,
    productspecification_version AS productgroup_productspecification_version,
    productspecification_id AS productgroup_productspecification_id,
    productspecification_kindofelementname AS productgroup_productspecification_kindofelementname,
    productspecification_productcode AS productgroup_productspecification_productcode,
    productspecification_txmetachange AS productgroup_productspecification_txmetachange,
    productspecification_txmetasource AS productgroup_productspecification_txmetasource,
    meta_load_dts
  FROM sdp.sales_affinity.int_prodass_prodspec AS productgroup
  WHERE
    productspecification_kindofelementname = 'Product Group'
)
SELECT DISTINCT
  coveragespecification_id,
  coveragespecification_name,
  coveragespecification_productcode,
  coveragespecification_txtypecode,
  coveragespecification_txmetachange,
  coveragespecification_txmetasource,
  productassociation_id,
  productassociation_productspecification_associatedproductspecificationbaseid,
  productassociation_coveragespecification_associatedproductspecificationbaseid,
  productassociation_productspecification_includingproductspecificationbaseid,
  productassociation_txmetachange,
  productassociation_txmetasource,
  productspecification_marketableperiodstart,
  productspecification_marketableperiodstartlocal,
  productspecification_marketableperiodend,
  productspecification_name,
  productspecification_txtypecode,
  productspecification_version,
  productspecification_id,
  productspecification_kindofelementname,
  productspecification_productcode,
  productspecification_txmetachange,
  productspecification_txmetasource,
  product_productassociation_id,
  product_productassociation_productspecification_associatedproductspecificationbaseid,
  product_productassociation_coveragespecification_associatedproductspecificationbaseid,
  product_productassociation_productspecification_includingproductspecificationbaseid,
  product_productassociation_txmetachange,
  product_productassociation_txmetasource,
  product_productspecification_marketableperiodstart,
  product_productspecification_marketableperiodstartlocal,
  product_productspecification_marketableperiodend,
  product_productspecification_name,
  product_productspecification_txtypecode,
  product_productspecification_version,
  product_productspecification_id,
  product_productspecification_kindofelementname,
  product_productspecification_productcode,
  product_productspecification_txmetachange,
  product_productspecification_txmetasource,
  productgroup_productassociation_id,
  productgroup_productassociation_productspecification_associatedproductspecificationbaseid,
  productgroup_productassociation_coveragespecification_associatedproductspecificationbaseid,
  productassociation_productspecification_includingproductspecificationbaseid AS productgroup_productassociation_productspecification_includingproductspecificationbaseid,
  productgroup_productassociation_txmetachange,
  productgroup_productassociation_txmetasource,
  productgroup_productspecification_marketableperiodstart,
  productgroup_productspecification_marketableperiodstartlocal,
  productgroup_productspecification_marketableperiodend,
  productgroup_productspecification_name,
  productgroup_productspecification_txtypecode,
  productgroup_productspecification_version,
  productgroup_productspecification_id,
  productgroup_productspecification_kindofelementname,
  productgroup_productspecification_productcode,
  productgroup_productspecification_txmetachange,
  productgroup_productspecification_txmetasource,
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
    COALESCE(configuredproduct.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(product.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(productgroup.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(c.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(sales_affinity.int_object) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM configuredproduct
LEFT JOIN product
  ON configuredproduct.productspecification_id = product.product_productassociation_productspecification_associatedproductspecificationbaseid
LEFT JOIN productgroup
  ON product.product_productspecification_id = productgroup.productgroup_productassociation_productspecification_associatedproductspecificationbaseid
LEFT JOIN sdp.sales_affinity.int_category AS c
  ON configuredproduct.productspecification_id = c.categorymembership_productspecification_categorizedsubjectid
