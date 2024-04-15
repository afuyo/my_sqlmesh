{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}

with int_claim_activity_start_end as (
    select
    *
    from {{ ref('int_claim_activity_start_end') }}    


), average_manual_activity_duration as (
    -- Average to be used later as equivalent duration for automated activities
    select 
    activity, 
    activity_impact_level , 
    loss_type_name , 
    _source_eventtype,
    sum(activity_duration_sec) as activity_duration_sec, 
    count(activity) as activity_count,
    coalesce(try(cast(sum(activity_duration_sec) as decimal(20,4))/cast(count(activity) as decimal(20,4))), 0) as average_duration_sec
    from int_claim_activity_start_end
    where activity_duration_sec <= {{ gw_activity_duration_cap_limit() }}
    and date_diff('month', {{ convert_string_to_timestamp('notificationdate') }}, current_date) <= {{ gw_activity_average_duration_period() }}
    and activity is not null
    group by 1, 2, 3, 4
    having count(activity) >= {{ gw_activity_count_minimum() }}

), final as (
    select * from average_manual_activity_duration
)

select * from final
