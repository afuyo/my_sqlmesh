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
        json_extract_scalar(m.feature_json, '$.seller_group_id') as tegningsagentur,
        to_hex(md5(to_utf8(json_extract_scalar(m.feature_json, '$.seller_fullname')))) as seller
    from
        {{ ref('int_product_activity3') }} m

    where
        m.activity = 'inforce'
    and json_extract_scalar(m.feature_json, '$.version') = '999'
    and m.ts  between cast('2022-07-01' as date) and current_date + interval '365' day

) 

{{
    generate_metrics_cube (
        source_cte = 'cte_prep',
        anchor_date = 'activity_ts',
        metric_calculation = 'sum(revenue_impact)',
        metric_slices = [
                ['tegningsagentur'],
                ['seller']
        ],
        date_slices = ['month'],
        include_overall_total = false
    )
}}