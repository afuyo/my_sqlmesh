MODEL (
  name sales_dk.int_productagreement_abandoned_stream,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_load_dts,
    batch_size 360
  ),
  audits (
    UNIQUE_COMBINATION_OF_COLUMNS_NON_BLOCKING(columns := (ts, product, activity))
  ),
  start '2021-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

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
    agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    person_name__firstname,
    person_name__lastname,
    seller__userid,
    seller__username,
    insurance_agency__identifier,
    CONCAT(insuranceagreement_id, ':', coveragespecification_productcode) AS premium_id,
    meta_load_dts
  FROM sales_dk.int_productagreement_obt AS productagreement_activity
  WHERE
    1 = 1
    AND productagreement_activity.agreementstatuschangeactivity_typename IN ('BSAF', 'BSAÆ', 'BSFE', 'BSKA', 'BSKF', 'BSTB')
    AND productagreement_activity.insuranceagreement_typename = 'PREPOLICY'
    AND NOT productagreement_activity.coveragespecification_productcode IN ('ULD@', 'HD@D', 'FVS@', 'H3R@', 'Å2@R', 'U5R@', 'L3R@', 'LBS@', 'H4R@', 'BUR@', 'Å2@V', 'BD@D', 'HER@', 'R@RS', 'LUR@', 'FD@D', 'H5R@')
), premium_type AS (
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity.productspecification_productcode,
    productagreement_activity.premium_amount,
    productagreement_activity.agreementstatuschangeactivity_activitykey,
    productagreement_activity.agreementstatuschangeactivity_masteragreement_subjectid,
    productagreement_activity.agreementstatuschangeactivity_typename,
    productagreement_activity.agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    productagreement_activity.person_name__firstname,
    productagreement_activity.person_name__lastname,
    productagreement_activity.seller__userid,
    productagreement_activity.seller__username,
    productagreement_activity.insurance_agency__identifier,
    meta_load_dts,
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
    productagreement_activity.agreementstatuschangeactivity_activitykey,
    productagreement_activity.agreementstatuschangeactivity_masteragreement_subjectid,
    productagreement_activity.agreementstatuschangeactivity_typename,
    productagreement_activity.agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    productagreement_activity.person_name__firstname,
    productagreement_activity.person_name__lastname,
    productagreement_activity.seller__userid,
    productagreement_activity.seller__username,
    productagreement_activity.insurance_agency__identifier,
    meta_load_dts
), premium_detail AS (
  SELECT
    premium_type.insuranceagreement_id,
    premium_type.insuranceagreement_identifier,
    premium_type.insuranceagreement_version,
    premium_type.insuranceagreement_txtypecode,
    premium_type.insuranceagreement_typename,
    premium_type.productspecification_productcode,
    premium_type.premium_amount,
    premium_type.agreementstatuschangeactivity_activitykey,
    premium_type.agreementstatuschangeactivity_masteragreement_subjectid,
    premium_type.agreementstatuschangeactivity_typename,
    premium_type.agreementstatuschangeactivity_txmetasourceupdatedddatetime,
    premium_type.person_name__firstname,
    premium_type.person_name__lastname,
    premium_type.seller__userid,
    premium_type.seller__username,
    premium_type.insurance_agency__identifier,
    '[' || feature_json || ']' AS feature_json,
    meta_load_dts
  FROM premium_type
), activity_feature_json AS (
  SELECT
    UUID() AS activity_id,
    @parse_tosca_ts(meta_load_dts, 'meta_load_dts'),
    meta_load_dts AS ts,
    agreementstatuschangeactivity_txmetasourceupdatedddatetime AS ts2,
    insuranceagreement_identifier AS product, /* meta_load_dts as ts, */
    'quote abandoned' AS activity,
    insuranceagreement_id AS anonymous_product_id,
    'null' AS link,
    premium_amount AS revenue_impact,
    0 AS activity_occurence,
    CURRENT_TIMESTAMP AS activity_repeated_at, /* just a placeholder */
    JSON_OBJECT(
      'version': insuranceagreement_version,
      'insuranceagreement_txtypecode': insuranceagreement_txtypecode,
      'insuranceagreement_typename': insuranceagreement_typename,
      'agreement_activity_id': agreementstatuschangeactivity_activitykey,
      'agreement_activity': agreementstatuschangeactivity_typename,
      'product_code': productspecification_productcode,
      'person_name__firstname': person_name__firstname,
      'person_name__lastname': person_name__lastname,
      'seller__userid': seller__userid,
      'seller__username': seller__username,
      'insurance_agency__identifier': insurance_agency__identifier,
      'premium': feature_json
    ) AS feature_json
  FROM premium_detail AS premium_detail
), final AS (
  SELECT
    activity_id,
    ts,
    ts2,
    meta_load_dts,
    product,
    activity,
    anonymous_product_id,
    link,
    revenue_impact,
    ROW_NUMBER() OVER (PARTITION BY activity, product ORDER BY ts ASC) AS activity_occurrence,
    LEAD(ts) OVER (PARTITION BY product ORDER BY ts) AS activity_repeated_at,
    feature_json
  FROM activity_feature_json
)
SELECT
  activity_id,
  ts2 AS ts,
  meta_load_dts,
  product,
  activity,
  anonymous_product_id,
  link,
  revenue_impact,
  activity_occurrence,
  activity_repeated_at,
  feature_json
FROM final
WHERE
  meta_load_dts BETWEEN @start_dt AND @end_dt
