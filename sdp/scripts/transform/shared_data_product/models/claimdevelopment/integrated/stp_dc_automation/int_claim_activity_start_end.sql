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
    if(upper(json_extract_scalar(feature_json, '$.activity_performer_username')) not in {{automated_users}}, 1, 0) as manual_activity,
    if(activity = 'Vist', 1, 0) as view_activity
    from {{ ref('int_claim_activity_no') }}    

), activity_only_manual as (
    select * from int_claim_activity
    where manual_activity = 1

), activity_start_and_end_ts as (
    select
    *,
    json_extract_scalar(feature_json, '$.notificationdate') as notificationdate,
    -- If manual activity use prior activity timestamp as start_ts, 
    -- if automatic activity or manual activity 'Vist', set start_ts = end_ts
    if(manual_activity = 0 or activity = 'Vist', ts, coalesce(lag(ts,1) over (partition by claim_number order by ts, activity_id), ts)) as start_ts,
    ts end_ts,
    json_extract_scalar(feature_json, '$.activity_performer_username') as user,
    json_extract_scalar(feature_json, '$.activity_impact_level') as activity_impact_level,
    json_extract_scalar(feature_json, '$.loss_type_name') as loss_type_name
    from activity_only_manual

), activity_with_duration as (
    -- Calculate duration in seconds, but ignore (set to 0) if more than XXX number of seconds.
    select 
    *,
    if(coalesce(date_diff('second', start_ts, end_ts), 0) <= {{ gw_activity_duration_cap_limit() }}, coalesce(date_diff('second', start_ts, end_ts), 0), 0) activity_duration_sec
    from activity_start_and_end_ts

), final as (
    select * from activity_with_duration
)

select * from final
