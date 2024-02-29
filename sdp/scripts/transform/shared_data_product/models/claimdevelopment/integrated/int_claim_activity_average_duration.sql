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
    sum(activity_duration) as activity_duration, 
    count(activity) as activity_count,
    coalesce(try(sum(activity_duration)/count(activity)), 0) as equivalent_average
    from int_claim_activity_duration
    where activity_duration < 15
    and activity is not null
    group by 1, 2, 3

), final as (
    select * from average_activity_duration
)

select * from final
