/**
It is a hack and we can not find reliable event for inforce. Still looking.
IKRA is good candidate but it is only available for agreement with in force dates in the future.
Meanwhile using info from insuranceagreement and insuranceagreemetstatus. See coelesce statements below.

**/
{{
  config(
    materialized = 'table',
    )
}}

with activity_premium_beda as (

    select * from {{ ref('int_product_obt') }}
    where premium_typename in ('Policy_Level_Coverage_Net_Premium', 'HELÅRLIG-IALT-PRM')
    and insuranceagreementstatus_code = 'In Force'
  --  and insuranceagreement_id = 'TOSCA.ZB|A6:6055003903894|993'
   -- and product_nr = '6055003903894'




), activity_json as (

    select
          activity_premium_beda.version,
          activity_premium_beda.productspecification_fk,
          activity_premium_beda.insuranceagreement_starteventtime,
          activity_premium_beda.effectiveperiodstart,
          activity_premium_beda.effectiveperiodend,
          activity_premium_beda.insuranceagreement_id,
          activity_premium_beda.product_nr,
          activity_premium_beda.insuranceagreement_txtypecode,
          activity_premium_beda.insuranceagreement_typename,
          activity_premium_beda.insuranceagreementstatus_name,
          activity_premium_beda.insuranceagreementstatus_code,
          coalesce(activity_premium_beda.agreement_activity_id, activity_premium_beda.insuranceagreement_id) as agreement_activity_id,
          coalesce(activity_premium_beda.agreement_activity_creationdatetime,activity_premium_beda.insuranceagreement_starteventtime) as agreement_activity_creationdatetime,
          activity_premium_beda.agreement_activity_txtypecode,
          coalesce(activity_premium_beda.premium_txtypecode,premium_typename) as premium_txtypecode,
          activity_premium_beda.agreement_activity_text,
          activity_premium_beda.agreement_activity,
          activity_premium_beda.amount,
          activity_premium_beda.premium_typename,
          activity_premium_beda.premium_id,
          activity_premium_beda.customer_fullname,
          activity_premium_beda.customer_party_id,
          activity_premium_beda.seller_fullname,
          activity_premium_beda.seller_group_id,
          activity_premium_beda.product_ts



    from activity_premium_beda


), premium_by_activity as
(
    select
        activity_json.version,
        activity_json.productspecification_fk,
        activity_json.insuranceagreement_starteventtime,
        activity_json.effectiveperiodstart,
        activity_json.effectiveperiodend,
        activity_json.insuranceagreement_id,
        activity_json.product_nr,
        activity_json.insuranceagreement_txtypecode,
        activity_json.insuranceagreement_typename,
        activity_json.insuranceagreementstatus_name,
        activity_json.insuranceagreementstatus_code,
        activity_json.agreement_activity_id,
        activity_json.agreement_activity_creationdatetime,
        activity_json.agreement_activity_txtypecode,
        activity_json.agreement_activity_text,
        activity_json.agreement_activity,
        activity_json.premium_typename,
        activity_json.customer_fullname,
        activity_json.customer_party_id,
        activity_json.seller_fullname,
        activity_json.seller_group_id,
         activity_json.product_ts,
        listagg('{"premium_id":"'||premium_id||'","premium_txtypecode":"'||premium_txtypecode||'","amount":"'||format('%.1f',amount)||'"}',',') within group(order by insuranceagreement_typename) as feature_json
    from activity_json
    {{dbt_utils.group_by(22)}}

), premium_by_activity2 as
(
    select
        premium_by_activity.version,
        premium_by_activity.productspecification_fk,
        premium_by_activity.insuranceagreement_starteventtime,
        premium_by_activity.effectiveperiodstart,
        premium_by_activity.effectiveperiodend,
        premium_by_activity.insuranceagreement_id,
        premium_by_activity.product_nr,
        premium_by_activity.insuranceagreement_txtypecode,
        premium_by_activity.insuranceagreement_typename,
        premium_by_activity.insuranceagreementstatus_name,
        premium_by_activity.insuranceagreementstatus_code,
        premium_by_activity.agreement_activity_id,
        premium_by_activity.agreement_activity_creationdatetime,
        premium_by_activity.agreement_activity_txtypecode,
        premium_by_activity.agreement_activity_text,
        premium_by_activity.agreement_activity,
        premium_by_activity.premium_typename,
        premium_by_activity.customer_fullname,
        premium_by_activity.customer_party_id,
        premium_by_activity.seller_fullname,
        premium_by_activity.seller_group_id,
        premium_by_activity.product_ts,
        '"premium_detail":['||feature_json||']' as feature_json
    from premium_by_activity

), premium_by_activity3 as
(
    select
        premium_by_activity2.version,
        premium_by_activity2.productspecification_fk,
        premium_by_activity2.insuranceagreement_starteventtime,
        premium_by_activity2.effectiveperiodstart,
        premium_by_activity2.effectiveperiodend,
        premium_by_activity2.insuranceagreement_id,
        premium_by_activity2.product_nr,
        premium_by_activity2.insuranceagreement_txtypecode,
        premium_by_activity2.insuranceagreement_typename,
        premium_by_activity2.insuranceagreementstatus_name,
        premium_by_activity2.insuranceagreementstatus_code,
        premium_by_activity2.agreement_activity_id,
        premium_by_activity2.agreement_activity_creationdatetime,
        premium_by_activity2.agreement_activity_txtypecode,
        premium_by_activity2.agreement_activity_text,
        premium_by_activity2.agreement_activity,
        premium_by_activity2.customer_fullname,
        premium_by_activity2.customer_party_id,
        premium_by_activity2.seller_fullname,
        premium_by_activity2.seller_group_id,
        premium_by_activity2.product_ts,
       '['|| listagg('{'||feature_json||',"typeid":"'||premium_typename||'"}',',') within group(order by premium_typename)||']' as feature_json
    from premium_by_activity2
    {{dbt_utils.group_by(21)}}

)
, premium_by_activity_json as (
    select
        premium_by_activity3.agreement_activity_id as activity_id,
        --try_cast(replace(premium_by_activity3.agreement_activity_creationdatetime,'T',' ') as timestamp(6)) as ts,
        premium_by_activity3.product_ts as ts,
        premium_by_activity3.product_nr as product,
        'inforce' as activity,
        premium_by_activity3.insuranceagreement_id as  anonymous_product_id,
        'null' as link,

        premium_by_activity3.feature_json as amount2,
        0 as activity_occurence,
        current_timestamp(6) as activity_repeated_at,
        json_object('version': version,
                'productspecification_fk':productspecification_fk,
                'insuranceagreement_starteventtime':insuranceagreement_starteventtime,
                'effectiveperiodstart':effectiveperiodstart,
                'effectiveperiodend':effectiveperiodend,
                'insuranceagreement_id':insuranceagreement_id,
                'product_nr':product_nr,
                'insuranceagreement_txtypecode':insuranceagreement_txtypecode,
                'insuranceagreement_typename':insuranceagreement_typename,
                'insuranceagreementstatus_name':insuranceagreementstatus_name,
                'insuranceagreementstatus_code':insuranceagreementstatus_code,
                'agreement_activity_id':agreement_activity_id,
                'agreement_activity_creationdatetime':agreement_activity_creationdatetime,
                'agreement_activity_txtypecode':agreement_activity_txtypecode,
                'agreement_activity_text':agreement_activity_text,
                'agreement_activity':agreement_activity,
                'customer_fullname':customer_fullname,
                'customer_party_id':customer_party_id,
                'seller_fullname':seller_fullname,
                'seller_group_id':seller_group_id,
                'premium':feature_json
                ) as feature_json
    from premium_by_activity3

),
 final as (

    select
        activity_id,
        ts,
        product,
        activity,
        anonymous_product_id,
        feature_json,
        activity_json.amount as revenue_impact,
        link,
        row_number() over (partition by activity, product order by ts asc) as activity_occurrence,
       -- rank() over (partition by activity, product order by ts asc) as activity_occurrence2,
        lead(ts) over (partition by product order by ts) as activity_repeated_at
    from premium_by_activity_json
    left join activity_json
    on premium_by_activity_json.activity_id = activity_json.agreement_activity_id
    where activity_json.premium_txtypecode = 'HELÅRLIG-IALT-PRM'



) select * from final

