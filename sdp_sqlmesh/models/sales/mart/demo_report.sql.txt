MODEL (
  name sales.demo_report,
  kind FULL
);

WITH base /* where product = '6530000967235' */ /* where product = '6055003903894' */ AS (
  SELECT
    product,
    revenue_impact,
    ts,
    activity,
    anonymous_product_id,
    JSON_PARSE(JSON_VALUE(feature_json, 'lax $.premium')) AS premium_json,
    JSON_QUERY(feature_json, ' lax $.seller_fullname') AS seller_fullname, /* contains quotes */
    JSON_EXTRACT_SCALAR(feature_json, '$.seller_fullname') AS seller_fullname2,
    JSON_EXTRACT_SCALAR(feature_json, '$.customer_fullname') AS customer_fullname,
    JSON_EXTRACT_SCALAR(feature_json, '$.customer_party_id') AS FF_NR,
    JSON_EXTRACT_SCALAR(feature_json, '$.productspecification_fk') AS produktgruppe,
    JSON_EXTRACT_SCALAR(feature_json, '$.agreement_activity_creationdatetime') AS behand_dato,
    JSON_EXTRACT_SCALAR(feature_json, '$.effectiveperiodstart') AS ikraft_dato,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreement_txtypecode') AS type,
    JSON_EXTRACT_SCALAR(feature_json, '$.version') AS version,
    JSON_EXTRACT_SCALAR(feature_json, '$.agreement_activity') AS agreement_activity,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreement_typename') AS insuranceagreement_typename,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreementstatus_code') AS insuranceagreementstatus_code,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreementstatus_name') AS insuranceagreementstatus_name,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts DESC) AS next_revenue,
    LAG(revenue_impact) OVER (PARTITION BY activity, product ORDER BY ts) AS prev_revenue
  FROM sales.int_sales_activity
), base_json AS (
  SELECT
    JSON_EXTRACT_SCALAR(premium_detail, '$.premium_txtypecode') AS premium_txtypecode,
    JSON_EXTRACT_SCALAR(premium, '$.typeid') AS premium_typeid,
    TRY_CAST(JSON_EXTRACT_SCALAR(premium_detail, '$.amount') AS DECIMAL(10, 2)) AS premium_amount,
    FF_NR, /* coalesce(try_cast(premium.amount as decimal(10,2)),99999999) */
    anonymous_product_id,
    insuranceagreement_typename,
    seller_fullname2,
    customer_fullname,
    product,
    revenue_impact,
    ts,
    produktgruppe,
    behand_dato,
    ikraft_dato,
    type,
    COALESCE(revenue_impact - prev_revenue, revenue_impact) AS beloeb, /* next_revenue - revenue_impact as beloeb, */
    activity,
    insuranceagreementstatus_code,
    insuranceagreementstatus_name,
    agreement_activity,
    version
  FROM base
  CROSS JOIN UNNEST(premium_json::ARRAY(JSON)) AS x(premium)
  CROSS JOIN UNNEST(CAST(JSON_EXTRACT(premium, '$.premium_detail') AS ARRAY(JSON))) AS y(premium_detail)
)
SELECT
  produktgruppe,
  ts,
  agreement.meta_load_dts AS kafka_timestamp,
  FF_NR,
  anonymous_product_id,
  product AS produktnummer,
  insuranceagreement_typename,
  activity,
  base_json.version,
  behand_dato,
  ikraft_dato,
  type,
  beloeb,
  COALESCE(
    premium_amount - TRY_CAST(LAG(premium_amount) OVER (PARTITION BY activity, premium_txtypecode ORDER BY ts) AS DECIMAL(10, 2)),
    premium_amount
  ) AS dekkning_beloeb, /* beloeb_prev, */ /* revenue_impact, */
  premium_amount,
  customer_fullname,
  seller_fullname2,
  insuranceagreementstatus_code,
  insuranceagreementstatus_name,
  premium_txtypecode,
  agreement_activity
FROM base_json
INNER JOIN agreement.rhs_insuranceagreement AS agreement
  ON base_json.anonymous_product_id = agreement.id /* just to compare the timestamps */
