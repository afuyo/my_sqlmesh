{{
  config(
    materialized = 'table',
    )
}}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity_dk') }}

), claim_activity_unpacked as (
    select
    activity_id,
    ts,
    claim_number,
    activity,
    anonymous_claim_id,
    _source_eventtype,
    json_extract_scalar(feature_json, '$.activity_impact_level') as activity_impact_level,
    json_extract_scalar(feature_json, '$.claim_source') as claim_source,
    cast(json_extract_scalar(feature_json, '$.claim_number_of_exposures') as bigint) as claim_number_of_exposures,
    json_extract_scalar(feature_json, '$.line_of_business') as line_of_business,
    json_extract_scalar(feature_json, '$.claim_stplevel') as claim_stplevel,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.notificationdate')") }} as notificationdate,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.lossdate')") }} as lossdate,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.claim_closedate')") }} as claim_closedate,
    json_extract_scalar(feature_json, '$.lossnotification_method') as lossnotification_method,
    --json_extract_scalar(feature_json, '$.claim_closedoutcome') as claim_closedoutcome,
    --json_extract_scalar(feature_json, '$.claimstatus_typecode') as claimstatus_typecode,
    --json_extract_scalar(feature_json, '$.claimstatus_name') as claimstatus_name,
    json_extract_scalar(feature_json, '$.claim_createuser_username') as claim_createuser_username,
    json_extract_scalar(feature_json, '$.claim_createuser_fullname') as claim_createuser_fullname,
    json_extract_scalar(feature_json, '$.claim_assigneduser_username') as claim_assigneduser_username,
    json_extract_scalar(feature_json, '$.claim_assigneduser_fullname') as claim_assigneduser_fullname,
    json_extract_scalar(feature_json, '$.claim_assigned_group') as claim_assigned_group,
    json_extract_scalar(feature_json, '$.activity_createuser_username') as activity_createuser_username,
    json_extract_scalar(feature_json, '$.activity_createuser_fullname') as activity_createuser_fullname,
    json_extract_scalar(feature_json, '$.activity_closeuser_username') as activity_closeuser_username,
    json_extract_scalar(feature_json, '$.activity_closeuser_fullname') as activity_closeuser_fullname,
    json_extract_scalar(feature_json, '$.activity_updateuser_username') as activity_updateuser_username,
    json_extract_scalar(feature_json, '$.activity_updateuser_fullname') as activity_updateuser_fullname,
    json_extract_scalar(feature_json, '$.activity_assigneduser_username') as activity_assigneduser_username,
    json_extract_scalar(feature_json, '$.activity_assigneduser_fullname') as activity_assigneduser_fullname,
    json_extract_scalar(feature_json, '$.activity_assignedbyuser_username') as activity_assignedbyuser_username,
    json_extract_scalar(feature_json, '$.activity_assignedbyuser_fullname') as activity_assignedbyuser_fullname,
    json_extract_scalar(feature_json, '$.activity_assignedgroup') as activity_assignedgroup,
    json_extract_scalar(feature_json, '$.activity_performer_username') as activity_performer_username,
    json_extract_scalar(feature_json, '$.activity_performer_fullname') as activity_performer_fullname,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.activity_escalationdate')") }} as activity_escalationdate,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.activity_assignmentdate')") }} as activity_assignmentdate,
    {{ convert_string_to_timestamp("json_extract_scalar(feature_json, '$.activity_targetdate')") }} as activity_targetdate,
    json_extract_scalar(feature_json, '$.activity_priority') as activity_priority,
    json_extract_scalar(feature_json, '$.activity_subject') as activity_subject,
    json_extract_scalar(feature_json, '$.activity_description') as activity_description,
    json_extract_scalar(feature_json, '$.activitypattern_subject') as activitypattern_subject,
    json_extract_scalar(feature_json, '$.activitypattern_targetdays') as activitypattern_targetdays,
    json_extract_scalar(feature_json, '$.activitypattern_escalationdays') as activitypattern_escalationdays,
    json_extract_scalar(feature_json, '$.activitypattern_code') as activitypattern_code,
    json_extract_scalar(feature_json, '$.activity_type_typecode') as activity_type_typecode,
    json_extract_scalar(feature_json, '$.activity_type_name') as activity_type_name,
    --json_extract_scalar(feature_json, '$.productcode') as productcode,
    --json_extract_scalar(feature_json, '$.productname') as productname,
    --json_extract_scalar(feature_json, '$.productgroupcode') as productgroupcode,
    --json_extract_scalar(feature_json, '$.productgroupname') as productgroupname,
    --json_extract_scalar(feature_json, '$.claim_tier_typecode') as claim_tier_typecode,
    --json_extract_scalar(feature_json, '$.claim_tier_name') as claim_tier_name,
    json_extract_scalar(feature_json, '$.loss_cause_typecode') as loss_cause_typecode,
    json_extract_scalar(feature_json, '$.loss_cause_name') as loss_cause_name,
    json_extract_scalar(feature_json, '$.loss_cause_reason_typecode') as loss_cause_reason_typecode,
    json_extract_scalar(feature_json, '$.loss_cause_reason_name') as loss_cause_reason_name,
    json_extract_scalar(feature_json, '$.loss_type_typecode') as loss_type_typecode,
    json_extract_scalar(feature_json, '$.loss_type_name') as loss_type_name
    --json_extract_scalar(feature_json, '$.loss_subcause_typecode') as accident_type_typecode,
    --json_extract_scalar(feature_json, '$.loss_subcause_name') as accident_type_name
    from
    int_claim_activity

), final as (
    select * from claim_activity_unpacked

)

select * from final
