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
        and json_extract_scalar(m.feature_json, '$.insuranceagreement_txtypecode') in ('NYTG','NYAS')
        and activity_occurrence= 1
        and m.ts  between cast('2022-07-01' as date) and current_date + interval '365' day
      --  and product= '6055004064870'
), cte_grouping_sets_prep as (
  select
    date_trunc('month', activity_ts)  as metric_month,
    'Total' as total_object,
    concat('{"dim_name": "segment", "dim_value": "', segment , '"}') as combination_1,
    concat('{"dim_name": "channel", "dim_value": "', channel , '"}') as combination_2,
    revenue_impact
  from
    cte_prep
  where cast(activity_ts as timestamp(6)) between cast('2022-01-01' as date) and current_date + interval '365' day
), cte_grouping_sets as (
  select
    metric_month,
    combination_1,
    combination_2,
    total_object,
    grouping(combination_1) as combination_1_bit,
    grouping(combination_2) as combination_2_bit,
    grouping(total_object) as total_bit,
    sum(revenue_impact) as metric_value
  from
    cte_grouping_sets_prep
  group by grouping sets (
    (metric_month, combination_1),
      (metric_month, combination_2),
      (metric_month, total_object)
    )
), cte_final as (
    select
        'mart_cube_new_revenue' as metric_model,
        --False as is_snapshot_reliant_metric,
        'activity_ts' as anchor_date,
        'month' as date_grain,

        metric_month as metric_date,
        case
          when combination_1_bit = 0 then coalesce(json_extract_scalar(combination_1, '$.dim_name'), 'null')
          when combination_2_bit = 0 then coalesce(json_extract_scalar(combination_2, '$.dim_name'), 'null')
          when total_bit = 0 then 'Total'
          end as slice_dimension,
        case
          when combination_1_bit = 0 then coalesce(json_extract_scalar(combination_1, '$.dim_value'), 'null')
          when combination_2_bit = 0 then coalesce(json_extract_scalar(combination_2, '$.dim_value'), 'null')

          when total_bit = 0 then 'Total'
          end as slice_value,
       'sum(revenue_impact)' as metric_calculation,
       metric_value

    from
      cte_grouping_sets
) select * from cte_final