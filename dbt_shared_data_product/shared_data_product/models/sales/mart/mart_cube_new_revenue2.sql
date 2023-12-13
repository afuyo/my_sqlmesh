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
        --json_extract_scalar(m.feature_json, '$.seller_group_id') as tegnigsagentur,
        --json_extract_scalar(m.feature_json, '$.seller_fullname') as agent,
         json_extract_scalar(m.feature_json, '$.seller_group_id') as channel,
        json_extract_scalar(m.feature_json, '$.seller_fullname') as segment
    from
        {{ ref('int_product_activity3') }} m

    where
        m.activity = 'inforce'
        and json_extract_scalar(m.feature_json, '$.insuranceagreement_txtypecode') in ('NYTG','NYAS')
        and activity_occurrence= 1
      --  and product= '6055004064870'
), cte_grouping_sets_prep as (
  select
    date_trunc('month', cast(activity_ts as timestamp(6)))  as metric_month,
    date_trunc('month', cast(activity_ts as timestamp(6))) as month_bit,
    'Total' as total_object,
    concat('{"dim_name": "segment", "dim_value": "', segment , '"}') as combination_1,
    concat('{"dim_name": "channel", "dim_value": "', channel , '"}') as combination_2,
    --concat('{"dim_name": "plan", "dim_value": "', plan , '"}') as combination_3,
    'null' as metric_denominators,
    'sum(revenue_impact)' as metric_calculation,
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
  where metric_month between cast('2022-01-01' as date) and current_date + interval '365' day
  group by grouping sets (
    (metric_month, combination_1),
      (metric_month, combination_2),
      (metric_month, total_object)
    )
) select * from cte_grouping_sets