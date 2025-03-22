MODEL (
  name sales_dk.int_productagreement_quoted_stream1,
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
    meta_load_dts
  FROM sales_dk.int_productagreement_obt AS productagreement_activity
  WHERE
    1 = 1
    AND productagreement_activity.agreementstatuschangeactivity_typename = 'BEDA'
    AND productagreement_activity.insuranceagreement_identifier = '6055003903894'
), final AS (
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
  FROM productagreement_activity
)
SELECT
  *
FROM final
