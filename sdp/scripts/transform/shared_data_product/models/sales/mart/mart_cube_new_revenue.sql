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
    and json_extract_scalar(m.feature_json, '$.version') = '999'
    and m.ts  between cast('2022-07-01' as date) and current_date + interval '365' day

) select * from cte_prep