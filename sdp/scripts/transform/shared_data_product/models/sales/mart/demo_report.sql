{{
  config(
    materialized = 'view',
    )
}}

with base as (

  select
    product,
    revenue_impact,
    ts,
    activity,
    anonymous_product_id,
    json_parse(json_value(feature_json, 'lax $.premium')) as premium_json,
    json_query(feature_json, ' lax $.seller_fullname') seller_fullname, --contains quotes
    json_extract_scalar(feature_json, '$.seller_fullname') as seller_fullname2,
    json_extract_scalar(feature_json, '$.customer_fullname') as customer_fullname,
    json_extract_scalar(feature_json, '$.customer_party_id') as FF_NR,
    json_extract_scalar(feature_json, '$.productspecification_fk') as produktgruppe,
    json_extract_scalar(feature_json, '$.agreement_activity_creationdatetime') as behand_dato,
    json_extract_scalar(feature_json, '$.effectiveperiodstart') as ikraft_dato,
    json_extract_scalar(feature_json, '$.insuranceagreement_txtypecode') as type,
    json_extract_scalar(feature_json, '$.version') as version,
    json_extract_scalar(feature_json, '$.agreement_activity') as agreement_activity,
    json_extract_scalar(feature_json, '$.insuranceagreement_typename') as insuranceagreement_typename,
    json_extract_scalar(feature_json, '$.insuranceagreementstatus_code') as insuranceagreementstatus_code,
     json_extract_scalar(feature_json, '$.insuranceagreementstatus_name') as insuranceagreementstatus_name,
    lag(revenue_impact) over(partition by activity,product order by ts desc) as next_revenue,
    lag(revenue_impact) over(partition by activity,product order by ts ) as prev_revenue

  from {{ ref('int_product_activity') }}
  --where product = '6530000967235'
  where product = '6055003903894'

), base_json as (
select
  json_extract_scalar(premium_detail, '$.premium_txtypecode') premium_txtypecode,
  json_extract_scalar(premium, '$.typeid') premium_typeid,
  try_cast(json_extract_scalar(premium_detail, '$.amount') as decimal(10,2)) as premium_amount,
   -- coalesce(try_cast(premium.amount as decimal(10,2)),99999999)
  FF_NR,
  anonymous_product_id,
  insuranceagreement_typename,
  seller_fullname2,
  customer_fullname,
  product ,
  revenue_impact,
  ts,
  produktgruppe,
  behand_dato,
  ikraft_dato,
  type,
  --next_revenue - revenue_impact as beloeb,
  coalesce(revenue_impact - prev_revenue, revenue_impact) as beloeb,
  activity,
  insuranceagreementstatus_code,
  insuranceagreementstatus_name,
  agreement_activity,
  version
from base
CROSS JOIN UNNEST(CAST(premium_json AS array(json))) AS x(premium)
CROSS JOIN UNNEST(CAST(json_extract(premium, '$.premium_detail') AS array(json))) AS y(premium_detail)


) select
   produktgruppe,
   ts,
   agreement.meta_load_dts as kafka_timestamp,
   FF_NR,
   anonymous_product_id,
   product as produktnummer,
   insuranceagreement_typename,
   activity,
   base_json.version,
   behand_dato,
   ikraft_dato,
   type,
   beloeb,
    --beloeb_prev,
   -- revenue_impact,
   coalesce(premium_amount- try_cast(lag(premium_amount) over(partition by activity,premium_txtypecode order by ts ) as decimal(10,2)), premium_amount) as dekkning_beloeb,
   premium_amount,
   customer_fullname,
   seller_fullname2,
   insuranceagreementstatus_code,
   insuranceagreementstatus_name,
   premium_txtypecode,
   agreement_activity

  from base_json
  inner join {{ ref('stg_insuranceagreement') }} agreement
  on base_json.anonymous_product_id = agreement.id