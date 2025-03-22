MODEL (
  name sales_dk.int_productagreement_obt,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

WITH base /*  and a.insuranceagreement_identifier = '6055003903894' */ AS (
  SELECT
    a.insuranceagreement_id,
    a.insuranceagreement_identifier,
    a.insuranceagreement_version,
    a.insuranceagreement_txtypecode,
    a.insuranceagreement_typename,
    a.structuralcomponentspecification_productcode,
    a.coveragespecification_productcode,
    a.productspecification_productcode,
    a.premium_amount,
    a.premium_amount_net,
    a.premium_amount_gross,
    b.agreementstatuschangeactivity_activitykey,
    b.agreementstatuschangeactivity_masteragreement_subjectid,
    b.agreementstatuschangeactivity_typename,
    b.agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    b.insuranceagent_agentnumber,
    a.meta_load_dts /* GREATEST(COALESCE(a.meta_load_dts, b.meta_load_dts)) AS meta_load_dts */
  FROM sdp.sales_dk.int_productagreement_dk AS a
  LEFT JOIN sdp.sales_dk.int_agreementstatuschangeactivity_dk AS b
    ON a.insuranceagreement_id = b.polvarident
  WHERE
    1 = 1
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
    agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    insuranceagent_agentnumber,
    meta_load_dts /* @parse_tosca_ts(meta_load_dts) */ /* @parse_unique_tosca_ts(meta_load_dts) */ /* @parse_unique_rnd_tosca_ts(meta_load_dts) */
  FROM base
)
SELECT
  *
FROM final
