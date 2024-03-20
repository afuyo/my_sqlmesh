{{
  config(
    materialized = 'table',
    )
}}

with int_claim_activity_duration as (
    select
    *
    from {{ ref('int_claim_activity_duration') }}    


), weighted_automation_fraction_components as (
    select 
    claim_number ,
    sum(case when manual_activity = 0 then equivalent_duration_sec else 0 end) as sum_automated_equivalent_duration_sec,
    sum(case when manual_activity = 1 then activity_duration_sec else 0 end) as sum_manual_activity_duration_sec
    from int_claim_activity_duration
    group by 1

), weighted_automation as (
    select 
    claim_number,
    sum_automated_equivalent_duration_sec,
    sum_manual_activity_duration_sec,
    coalesce(try(cast(sum_automated_equivalent_duration_sec as decimal(20,4)) / cast((sum_automated_equivalent_duration_sec + sum_manual_activity_duration_sec) as decimal(20,4))), 0) as weighted_automation
    from weighted_automation_fraction_components

), final as (
    select * from weighted_automation
)

select * from final
