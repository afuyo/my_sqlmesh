{{
  config(
    materialized = 'table',
    )
}}

with int_claim_activity_duration as (
    select
    *
    from {{ ref('int_claim_activity_duration') }}    

), average_activity_duration as (
    select 
    activity, 
    activity_impact_level , 
    loss_type_name , 
    _source_eventtype,
    sum(activity_duration) as activity_duration, 
    count(activity) as activity_count,
    coalesce(try(cast(sum(activity_duration) as decimal(10,2))/cast(count(activity) as decimal(10,2))), 0) as equivalent_average
    from int_claim_activity_duration
    where activity_duration < 900
    and date_diff('month', {{ convert_string_to_timestamp('notificationdate') }}, current_date) <= 2
    and activity is not null
    group by 1, 2, 3, 4

), final as (
    select * from average_activity_duration
)

select * from final
