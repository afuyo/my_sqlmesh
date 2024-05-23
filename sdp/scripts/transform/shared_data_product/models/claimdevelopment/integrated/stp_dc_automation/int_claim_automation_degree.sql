{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity_no') }}

), activity_count as (
    /*
    Count the number of automated activities perfomed on a claim as well as the
    the total number of activities.
    These will later be used to derive the degree of automation.
    */
	select 
    claim_number, 
	sum(if(upper(json_extract_scalar(feature_json, '$.activity_createuser_username')) in {{automated_users}}, 1, 0)) number_of_automated_activities,
	sum(1) total_number_of_activities
    from int_claim_activity 
	where activity <> 'Vist'
    group by 1


), automation_degree as (
    /* 
    Calculate automation degree
    */
    select 
    claim_number,
    activity_count.number_of_automated_activities,
    activity_count.total_number_of_activities,
    cast(activity_count.number_of_automated_activities as decimal(20,4)) / cast(activity_count.total_number_of_activities as decimal(20,4)) as automation_degree
    from 
    activity_count

), final as (
    select * from automation_degree
)

select * from final
