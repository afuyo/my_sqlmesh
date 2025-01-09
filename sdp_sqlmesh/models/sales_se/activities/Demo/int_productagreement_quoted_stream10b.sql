MODEL (
  name sales_se.int_productagreement_quoted_stream10b,
  kind FULL
);

WITH productagreement_quoted AS (
  SELECT
    productagreement_quoted.insuranceagreement_issuedatetime,
    productagreement_quoted.insuranceagreement_originalinceptiondatetime,
    productagreement_quoted.insuranceagreement_effectiveperiodstart,
    productagreement_quoted.insuranceagreement_effectiveperiodend,
    productagreement_quoted.insuranceagreement_id,
    productagreement_quoted.insuranceagreement_identifier,
    productagreement_quoted.insuranceagreement_txtypecode,
    productagreement_quoted.insuranceagreement_description,
    productagreement_quoted.structuralcomponent_id,
    productagreement_quoted.structuralcomponent_identifier,
    productagreement_quoted.structuralcomponent_version,
    productagreement_quoted.coverage_id,
    productagreement_quoted.coverage_name,
    productagreement_quoted.coveragespecification_productcode,
    productagreement_quoted.coveragespecification_txtypecode,
    productagreement_quoted.coveragespecification_name,
    productagreement_quoted.coveragespecification_id,
    productagreement_quoted.productspecification_id,
    productagreement_quoted.productspecification_name,
    productagreement_quoted.productspecification_description,
    productagreement_quoted.productspecification_productcode,
    productagreement_quoted.productassociation_id,
    productagreement_quoted.premium_id,
    productagreement_quoted.premium_amount,
    productagreement_quoted.premium_amountcurrency,
    productagreement_quoted.insuranceagreementstatus_code,
    productagreement_quoted.premiumprovisionspecification_id,
    productagreement_quoted.premiumprovisionspecification_description,
    productagreement_quoted.premiumprovisionspecification_name,
    productagreement_quoted.meta_load_dts
  FROM w41.sales_se.int_productagreement_obt AS productagreement_quoted
  WHERE
    productagreement_quoted.premiumprovisionspecification_id IN ('HAC.PremiumProvisionSpecification:ARSNETPREMIE')
    AND productagreement_quoted.insuranceagreementstatus_code = 'Quoted'
), premium_type AS (
  SELECT
    productagreement_quoted.insuranceagreement_issuedatetime,
    productagreement_quoted.insuranceagreement_originalinceptiondatetime,
    productagreement_quoted.insuranceagreement_effectiveperiodstart,
    productagreement_quoted.insuranceagreement_effectiveperiodend,
    productagreement_quoted.insuranceagreement_id,
    productagreement_quoted.insuranceagreement_identifier,
    productagreement_quoted.insuranceagreement_txtypecode,
    productagreement_quoted.insuranceagreement_description,
    productagreement_quoted.structuralcomponent_id,
    productagreement_quoted.structuralcomponent_identifier,
    productagreement_quoted.structuralcomponent_version,
    productagreement_quoted.coverage_id,
    productagreement_quoted.coverage_name,
    productagreement_quoted.coveragespecification_productcode,
    productagreement_quoted.coveragespecification_txtypecode,
    productagreement_quoted.coveragespecification_name,
    productagreement_quoted.coveragespecification_id,
    productagreement_quoted.productspecification_id,
    productagreement_quoted.productspecification_name,
    productagreement_quoted.productspecification_description,
    productagreement_quoted.productspecification_productcode,
    productagreement_quoted.productassociation_id,
    productagreement_quoted.premium_id,
    productagreement_quoted.premium_amount,
    productagreement_quoted.premium_amountcurrency,
    productagreement_quoted.insuranceagreementstatus_code,
    productagreement_quoted.premiumprovisionspecification_id,
    productagreement_quoted.premiumprovisionspecification_description,
    productagreement_quoted.premiumprovisionspecification_name,
    productagreement_quoted.meta_load_dts,
    LISTAGG(
      '{"premium_id":"' || premium_id || '","premium type":"' || premiumprovisionspecification_name || '","premium_amountcurrency":"' || premium_amountcurrency || '","premiumprovisionspecification_description":"' || premiumprovisionspecification_description || '","amount":"' || FORMAT('%.1f', premium_amount) || '"}',
      ','
    ) WITHIN GROUP (ORDER BY
      premiumprovisionspecification_name) AS feature_json
  FROM productagreement_quoted
  GROUP BY
    productagreement_quoted.insuranceagreement_issuedatetime,
    productagreement_quoted.insuranceagreement_originalinceptiondatetime,
    productagreement_quoted.insuranceagreement_effectiveperiodstart,
    productagreement_quoted.insuranceagreement_effectiveperiodend,
    productagreement_quoted.insuranceagreement_id,
    productagreement_quoted.insuranceagreement_identifier,
    productagreement_quoted.insuranceagreement_txtypecode,
    productagreement_quoted.insuranceagreement_description,
    productagreement_quoted.structuralcomponent_id,
    productagreement_quoted.structuralcomponent_identifier,
    productagreement_quoted.structuralcomponent_version,
    productagreement_quoted.coverage_id,
    productagreement_quoted.coverage_name,
    productagreement_quoted.coveragespecification_productcode,
    productagreement_quoted.coveragespecification_txtypecode,
    productagreement_quoted.coveragespecification_name,
    productagreement_quoted.coveragespecification_id,
    productagreement_quoted.productspecification_id,
    productagreement_quoted.productspecification_name,
    productagreement_quoted.productspecification_description,
    productagreement_quoted.productspecification_productcode,
    productagreement_quoted.productassociation_id,
    productagreement_quoted.premium_id,
    productagreement_quoted.premium_amount,
    productagreement_quoted.premium_amountcurrency,
    productagreement_quoted.insuranceagreementstatus_code,
    productagreement_quoted.premiumprovisionspecification_id,
    productagreement_quoted.premiumprovisionspecification_description,
    productagreement_quoted.premiumprovisionspecification_name,
    productagreement_quoted.meta_load_dts
)
SELECT
  *
FROM premium_type
