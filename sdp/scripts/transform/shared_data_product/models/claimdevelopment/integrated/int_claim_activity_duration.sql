{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}

with int_claim_activity as (
    select
    *,
    if(upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) not in {{automated_users}}, 1, 0) as manual_activity,
    if(activity = 'Vist', 1, 0) as view_activity
    from {{ ref('int_claim_activity') }}    

), activity_start_and_end_ts as (
    select
    *,
    json_extract_scalar(feature_json, '$.notificationdate') as notificationdate,
    -- If manual activity use prior activity timestamp as start_ts, 
    -- if automatic activity or manual activity 'Vist', set start_ts = end_ts
    if(manual_activity = 0 or activity = 'Vist', ts, coalesce(lag(ts,1) over (partition by claim_number order by ts, activity_id), ts)) as start_ts,
    ts end_ts,
    json_extract_scalar(feature_json, '$.activity_user_memoid') as user,
    json_extract_scalar(feature_json, '$.activity_impact_level') as activity_impact_level,
    json_extract_scalar(feature_json, '$.loss_type_name') as loss_type_name
    from int_claim_activity 

), activity_with_duration as (
    select 
    *,
    coalesce(date_diff('second', start_ts, end_ts), 0) activity_duration_sec
    from activity_start_and_end_ts

), average_manual_activity_duration as (
    -- Average to be used later as equivalent duration for automated activities
    select 
    activity, 
    activity_impact_level , 
    loss_type_name , 
    _source_eventtype,
    sum(activity_duration_sec) as activity_duration_sec, 
    count(activity) as activity_count,
    coalesce(try(cast(sum(activity_duration_sec) as decimal(10,2))/cast(count(activity) as decimal(10,2))), 0) as average_duration_sec
    from activity_with_duration
    where activity_duration_sec < 900
    and date_diff('month', {{ convert_string_to_timestamp('notificationdate') }}, current_date) <= 4
    and activity is not null
    group by 1, 2, 3, 4

), activity_with_equivalent_duration as (
    select 
    awd.activity_id,
    awd.ts,
    awd.claim_number,
    awd.activity,
    awd.anonymous_claim_id,
    awd._source_eventtype,
    awd.revenue_impact,
    awd.activity_occurrence,
    awd.activity_repeated_at,
    awd.feature_json,
    awd.manual_activity,
    awd.view_activity,
    awd.start_ts,
    awd.end_ts,
    awd.activity_duration_sec,
    coalesce(amad.average_duration_sec,0) as equivalent_duration_sec
    from activity_with_duration awd
    left join
    average_manual_activity_duration amad
    on awd.activity_impact_level = amad.activity_impact_level
    and awd.loss_type_name = amad.loss_type_name
    and awd.activity = amad.activity
    and awd._source_eventtype = amad._source_eventtype

), final as (
    select * from activity_with_equivalent_duration
)

select * from final
