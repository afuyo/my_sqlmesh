{{
  config(
    materialized = 'table',
    )
}}
      with cte_prep as (
    select
        product as product_id,
        m.ts as activity_ts,
        m.revenue_impact,
        m.activity,
         json_extract_scalar(m.feature_json, '$.seller_group_id') as channel,
        to_hex(md5(to_utf8(json_extract_scalar(m.feature_json, '$.seller_fullname')))) as segment
    from
        {{ ref('int_product_activity3') }} m

    where
        m.activity = 'inforce'
        and json_extract_scalar(m.feature_json, '$.insuranceagreement_txtypecode') in ('NYTG') --how do we handle NYAS
        and m.ts  between cast('2022-07-01' as date) and current_date + interval '365' day
), cte_grouping_sets_prep as (
  select
    date_trunc('month', activity_ts)  as metric_month,
    'Total' as total_object,
    concat('{"dim_name": "segment", "dim_value": "', segment , '"}') as combination_1,
    concat('{"dim_name": "channel", "dim_value": "', channel , '"}') as combination_2,
    revenue_impact
  from
    cte_prep
)
select * from cte_grouping_sets_prep