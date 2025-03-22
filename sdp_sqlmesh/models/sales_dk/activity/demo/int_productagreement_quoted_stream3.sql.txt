MODEL (
  name sales_dk.int_productagreement_quoted_stream3,
  kind FULL
);

/* QUOTED STREAM */
WITH productagreement_activity AS (
  SELECT
    insuranceagreement_id,
    insuranceagreement_identifier,
    insuranceagreement_version,
    insuranceagreement_txtypecode,
    insuranceagreement_typename,
    structuralcomponentspecification_productcode,
    coveragespecification_productcode,
    productspecification_productcode,
    premium_amount,
    premium_amount_net,
    premium_amount_gross,
    agreementstatuschangeactivity_activitykey,
    agreementstatuschangeactivity_masteragreement_subjectid,
    agreementstatuschangeactivity_typename,
    CONCAT(insuranceagreement_id, ':', coveragespecification_productcode) AS premium_id,
    meta_load_dts
  FROM sales_dk.int_productagreement_obt AS productagreement_activity
  WHERE
    1 = 1
    AND productagreement_activity.agreementstatuschangeactivity_typename = 'BEDA'
    AND productagreement_activity.insuranceagreement_identifier = '6055003903894'
), premium_type AS (
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity.productspecification_productcode, /* productagreement_activity.structuralcomponentspecification_productcode, */ /* productagreement_activity.coveragespecification_productcode, */
    productagreement_activity.premium_amount,
    productagreement_activity.premium_amount_net,
    productagreement_activity.premium_amount_gross,
    productagreement_activity.agreementstatuschangeactivity_activitykey,
    productagreement_activity.agreementstatuschangeactivity_masteragreement_subjectid,
    productagreement_activity.agreementstatuschangeactivity_typename,
    meta_load_dts, /* productagreement_activity.premium_id, */
    LISTAGG(
      '{"premium_id":"' || premium_id || '","coveragespecification_productcode":"' || coveragespecification_productcode || '","premium_amount_net":"' || FORMAT('%.1f', premium_amount_net::DOUBLE) || '","premium_amount_gross":"' || FORMAT('%.1f', premium_amount_gross::DOUBLE) || '"}',
      ','
    ) WITHIN GROUP (ORDER BY
      insuranceagreement_typename) AS feature_json
  FROM productagreement_activity
  GROUP BY
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity.productspecification_productcode,
    productagreement_activity.premium_amount,
    productagreement_activity.premium_amount_net,
    productagreement_activity.premium_amount_gross,
    productagreement_activity.agreementstatuschangeactivity_activitykey,
    productagreement_activity.agreementstatuschangeactivity_masteragreement_subjectid,
    productagreement_activity.agreementstatuschangeactivity_typename,
    meta_load_dts
), premium_detail AS (
  SELECT
    premium_type.insuranceagreement_id,
    premium_type.insuranceagreement_identifier,
    premium_type.insuranceagreement_version,
    premium_type.insuranceagreement_txtypecode,
    premium_type.insuranceagreement_typename,
    premium_type.productspecification_productcode, /* premium_type.structuralcomponentspecification_productcode, */ /* premium_type.coveragespecification_productcode, */
    premium_type.premium_amount,
    premium_type.premium_amount_net,
    premium_type.premium_amount_gross,
    premium_type.agreementstatuschangeactivity_activitykey,
    premium_type.agreementstatuschangeactivity_masteragreement_subjectid,
    premium_type.agreementstatuschangeactivity_typename,
    '"premium_detail":[' /* productagreement_activity.premium_id, */ || feature_json || ']' AS feature_json,
    meta_load_dts
  FROM premium_type
), final AS (
  SELECT
    insuranceagreement_id,
    insuranceagreement_identifier,
    insuranceagreement_version,
    insuranceagreement_txtypecode,
    insuranceagreement_typename,
    productspecification_productcode,
    premium_amount,
    agreementstatuschangeactivity_activitykey,
    agreementstatuschangeactivity_masteragreement_subjectid,
    agreementstatuschangeactivity_typename,
    feature_json,
    meta_load_dts
  FROM premium_type
)
SELECT
  *
FROM final
