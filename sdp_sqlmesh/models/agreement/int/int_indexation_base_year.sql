MODEL (
  name agreement.int_indexation_base_year,
  kind FULL
);

SELECT
  productattributespecification_id AS indexation_base_year_id,
  productattributespecification_productcode AS indexation_base_year_prouctcode,
  productattributespecification_version AS indexation_base_year_productversion,
  SUBSTRING(productattributespecification_txtypecode, 1, 4) AS indexation_base_year_year,
  meta_load_dts
FROM iceberg.agreement.enr_productattributespecification
WHERE
  productattributespecification_kindofelementname = 'Indexation base year'
