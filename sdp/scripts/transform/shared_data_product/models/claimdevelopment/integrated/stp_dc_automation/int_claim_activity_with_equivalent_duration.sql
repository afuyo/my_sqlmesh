{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}


with  activity_with_duration as (
    select 
    *
    from {{ ref('int_claim_activity_start_end') }}

), average_manual_activity_duration as (
    select 
    *
    from {{ ref('int_claim_activity_average_manual_duration') }}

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
    awd.manual_activity,
    awd.view_activity,
    awd.start_ts,
    awd.end_ts,
    awd.activity_duration_sec,
    coalesce(amad.average_duration_sec,0) as equivalent_duration_sec,
    json_extract_scalar(feature_json, '$.activity_impact_level') as activity_impact_level,
    json_extract_scalar(awd.feature_json, '$.claim_source') as claim_source,
    cast(json_extract_scalar(awd.feature_json, '$.claim_number_of_exposures') as bigint) as claim_number_of_exposures,
    json_extract_scalar(awd.feature_json, '$.line_of_business') as line_of_business,
    json_extract_scalar(awd.feature_json, '$.claim_stplevel') as claim_stplevel,
    {{ convert_string_to_timestamp("json_extract_scalar(awd.feature_json, '$.notificationdate')") }} as notificationdate,
    {{ convert_string_to_timestamp("json_extract_scalar(awd.feature_json, '$.lossdate')") }} as lossdate,
    {{ convert_string_to_timestamp("json_extract_scalar(awd.feature_json, '$.closedate')") }} as closedate,
    json_extract_scalar(awd.feature_json, '$.lossnotification_method') as lossnotification_method,
    json_extract_scalar(awd.feature_json, '$.claim_closedoutcome') as claim_closedoutcome,
    json_extract_scalar(awd.feature_json, '$.claimstatus_typecode') as claimstatus_typecode,
    json_extract_scalar(awd.feature_json, '$.claimstatus_name') as claimstatus_name,
    json_extract_scalar(awd.feature_json, '$.activity_performer_username') as activity_performer_username,
    json_extract_scalar(awd.feature_json, '$.activity_performer_fullname') as activity_performer_fullname,
    json_extract_scalar(awd.feature_json, '$.claim_assigned_group') as claim_assigned_group,
    json_extract_scalar(awd.feature_json, '$.productcode') as productcode,
    json_extract_scalar(awd.feature_json, '$.productname') as productname,
    json_extract_scalar(awd.feature_json, '$.productgroupcode') as productgroupcode,
    json_extract_scalar(awd.feature_json, '$.productgroupname') as productgroupname,
    json_extract_scalar(awd.feature_json, '$.claim_tier_typecode') as claim_tier_typecode,
    json_extract_scalar(awd.feature_json, '$.claim_tier_name') as claim_tier_name,
    json_extract_scalar(awd.feature_json, '$.loss_cause_typecode') as loss_cause_typecode,
    json_extract_scalar(awd.feature_json, '$.loss_cause_name') as loss_cause_name,
    json_extract_scalar(awd.feature_json, '$.loss_cause_reason_typecode') as loss_cause_reason_typecode,
    json_extract_scalar(awd.feature_json, '$.loss_cause_reason_name') as loss_cause_reason_name,
    json_extract_scalar(awd.feature_json, '$.loss_type_typecode') as loss_type_typecode,
    json_extract_scalar(awd.feature_json, '$.loss_type_name') as loss_type_name,
    json_extract_scalar(awd.feature_json, '$.loss_subcause_typecode') as accident_type_typecode,
    json_extract_scalar(awd.feature_json, '$.loss_subcause_name') as accident_type_name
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
