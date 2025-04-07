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
    a.meta_load_dts
  FROM sdp.sales_dk.int_productagreement_dk AS a
  LEFT JOIN sdp.sales_dk.int_agreementstatuschangeactivity_dk AS b
    ON a.insuranceagreement_id = b.polvarident
  WHERE
    1 = 1
), agentur AS (
  SELECT
    base.insuranceagreement_id,
    base.insuranceagreement_identifier,
    base.insuranceagreement_version,
    base.insuranceagreement_txtypecode,
    base.insuranceagreement_typename,
    base.structuralcomponentspecification_productcode,
    base.coveragespecification_productcode,
    base.productspecification_productcode,
    base.premium_amount,
    base.premium_amount_net,
    base.premium_amount_gross,
    base.agreementstatuschangeactivity_activitykey,
    base.agreementstatuschangeactivity_masteragreement_subjectid,
    base.agreementstatuschangeactivity_typename,
    base.agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    base.insuranceagent_agentnumber,
    base.meta_load_dts,
    seller.person_name__firstname,
    seller.person_name__lastname,
    seller.seller__userid,
    seller.seller__username,
    seller.insurance_agency__identifier
  FROM base
  LEFT JOIN sales_dk.int__sales_person1 AS seller
    ON base.insuranceagent_agentnumber = seller.seller__username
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
    person_name__firstname,
    person_name__lastname,
    seller__userid,
    seller__username,
    insurance_agency__identifier,
    meta_load_dts
  FROM agentur
)
SELECT
  *
FROM final
