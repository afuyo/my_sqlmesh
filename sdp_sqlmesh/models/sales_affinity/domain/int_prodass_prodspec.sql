/* This file is manually added by Pernilla Irevång JUne 12th-25 */
MODEL (
  name sales_affinity.int_prodass_prodspec,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

SELECT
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
  GREATEST(
    COALESCE(pa.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(ps.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(sales_affinity.int_productagreement9) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM sdp.agreement.enr_productassociation AS pa
LEFT JOIN sdp.agreement.enr_productspecification AS ps
  ON pa.productassociation_productspecification_includingproductspecificationbaseid = ps.productspecification_id
WHERE
  pa.productassociation_txmetasource = 'GWAFF'
  AND ps.productspecification_txmetasource = 'GWAFF'
  AND pa.productassociation_txmetachange = 'UpsertReplace'
  AND ps.productspecification_txmetachange = 'UpsertReplace'
