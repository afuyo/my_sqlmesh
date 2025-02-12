MODEL (
  name sales.sales_se_int_productagreement_inforce_stream2,
  kind FULL
);

WITH productagreement_activity AS (
  SELECT
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_issuedatetime,
    productagreement_activity.insuranceagreement_originalinceptiondatetime,
    productagreement_activity.insuranceagreement_effectiveperiodstart,
    productagreement_activity.insuranceagreement_effectiveperiodend,
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_description,
    productagreement_activity.structuralcomponent_id,
    productagreement_activity.structuralcomponent_identifier,
    productagreement_activity.structuralcomponent_version,
    productagreement_activity.coverage_id,
    productagreement_activity.coverage_name,
    productagreement_activity.coveragespecification_productcode,
    productagreement_activity.coveragespecification_txtypecode,
    productagreement_activity.coveragespecification_name,
    productagreement_activity.coveragespecification_id,
    productagreement_activity.productspecification_id,
    productagreement_activity.productspecification_name,
    productagreement_activity.productspecification_description,
    productagreement_activity.productspecification_productcode,
    productagreement_activity.productassociation_id,
    productagreement_activity.premium_id,
    productagreement_activity.premium_amount,
    productagreement_activity.premium_amountcurrency,
    productagreement_activity.premium_txmetasourceeventtime,
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.premiumprovisionspecification_id,
    productagreement_activity.premiumprovisionspecification_description,
    productagreement_activity.premiumprovisionspecification_name,
    productagreement_activity.meta_load_dts
  FROM sales_se.int_productagreement_obt AS productagreement_activity
  WHERE
    insuranceagreementstatus_code = 'In Force'
    AND insuranceagreement_identifier = '8950081508'
    AND premiumprovisionspecification_description = 'AP'
), premium_type /* productagreement_activity.meta_load_dts */ AS (
  SELECT
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_issuedatetime,
    productagreement_activity.insuranceagreement_originalinceptiondatetime,
    productagreement_activity.insuranceagreement_effectiveperiodstart,
    productagreement_activity.insuranceagreement_effectiveperiodend,
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_description,
    productagreement_activity.structuralcomponent_id,
    productagreement_activity.structuralcomponent_identifier,
    productagreement_activity.structuralcomponent_version,
    productagreement_activity.productspecification_name, /* productagreement_activity.coverage_id, */ /* productagreement_activity.coverage_name, */ /* productagreement_activity.coveragespecification_productcode, */ /*  productagreement_activity.coveragespecification_txtypecode, */ /* productagreement_activity.coveragespecification_name, */ /*  productagreement_activity.coveragespecification_id, */ /*  productagreement_activity.productspecification_id, */
    productagreement_activity.productspecification_description,
    productagreement_activity.productspecification_productcode,
    productagreement_activity.premium_txmetasourceeventtime, /*  productagreement_activity.productassociation_id, */ /*  productagreement_activity.premium_id, */
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.premiumprovisionspecification_id,
    productagreement_activity.premiumprovisionspecification_description,
    productagreement_activity.premiumprovisionspecification_name,
    LISTAGG(
      '{"premium_id":"' || premium_id || '","premium type":"' || premiumprovisionspecification_name || '","premium_amountcurrency":"' || premium_amountcurrency || '","premiumprovisionspecification_description":"' || premiumprovisionspecification_description || '","amount":"' || FORMAT('%.1f', premium_amount) || '"}',
      ','
    ) WITHIN GROUP (ORDER BY
      premiumprovisionspecification_name) AS feature_json /* productagreement_activity.meta_load_dts, */
  FROM productagreement_activity
  GROUP BY
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_issuedatetime,
    productagreement_activity.insuranceagreement_originalinceptiondatetime,
    productagreement_activity.insuranceagreement_effectiveperiodstart,
    productagreement_activity.insuranceagreement_effectiveperiodend,
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_description,
    productagreement_activity.structuralcomponent_id,
    productagreement_activity.structuralcomponent_identifier,
    productagreement_activity.structuralcomponent_version,
    productagreement_activity.productspecification_name, /*  productagreement_activity.coverage_id, */ /*  productagreement_activity.coverage_name, */ /*  productagreement_activity.coveragespecification_productcode, */ /*  productagreement_activity.coveragespecification_txtypecode, */ /*  productagreement_activity.coveragespecification_name, */ /*   productagreement_activity.coveragespecification_id, */ /*   productagreement_activity.productspecification_id, */
    productagreement_activity.productspecification_description,
    productagreement_activity.productspecification_productcode,
    productagreement_activity.premium_txmetasourceeventtime, /* productagreement_activity.productassociation_id, */ /*   productagreement_activity.premium_id, */
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.premiumprovisionspecification_id,
    productagreement_activity.premiumprovisionspecification_description,
    productagreement_activity.premiumprovisionspecification_name
)
SELECT
  *
FROM premium_type
