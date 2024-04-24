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
    ca.activity_id,
    ca.ts,
    ca.claim_number,
    ca.activity,
    ca._source_eventtype,
    json_extract_scalar(ca.feature_json, '$.claim_source') as claim_source,
    cast(json_extract_scalar(ca.feature_json, '$.claim_number_of_exposures') as bigint) as claim_number_of_exposures,
    json_extract_scalar(ca.feature_json, '$.line_of_business') as line_of_business,
    json_extract_scalar(ca.feature_json, '$.claim_stplevel') as claim_stplevel,
    {{ convert_string_to_timestamp("json_extract_scalar(ca.feature_json, '$.notificationdate')") }} as notificationdate,
    {{ convert_string_to_timestamp("json_extract_scalar(ca.feature_json, '$.lossdate')") }} as lossdate,
    {{ convert_string_to_timestamp("json_extract_scalar(ca.feature_json, '$.closedate')") }} as closedate,
    json_extract_scalar(ca.feature_json, '$.lossnotification_method') as lossnotification_method,
    --json_extract_scalar(ca.feature_json, '$.claim_closedoutcome') as claim_closedoutcome,
    --json_extract_scalar(ca.feature_json, '$.claimstatus_typecode') as claimstatus_typecode,
    --json_extract_scalar(ca.feature_json, '$.claimstatus_name') as claimstatus_name,
    json_extract_scalar(ca.feature_json, '$.activity_user_memoid') as activity_user_username,
    json_extract_scalar(ca.feature_json, '$.activity_user_fullname') as activity_user_fullname,
    json_extract_scalar(ca.feature_json, '$.claim_assigned_group') as claim_assigned_group,
    --json_extract_scalar(ca.feature_json, '$.productcode') as productcode,
    --json_extract_scalar(ca.feature_json, '$.productname') as productname,
    --json_extract_scalar(ca.feature_json, '$.productgroupcode') as productgroupcode,
    --json_extract_scalar(ca.feature_json, '$.productgroupname') as productgroupname,
    --json_extract_scalar(ca.feature_json, '$.claim_tier_typecode') as claim_tier_typecode,
    --json_extract_scalar(ca.feature_json, '$.claim_tier_name') as claim_tier_name,
    json_extract_scalar(ca.feature_json, '$.loss_cause_typecode') as loss_cause_typecode,
    json_extract_scalar(ca.feature_json, '$.loss_cause_name') as loss_cause_name,
    json_extract_scalar(ca.feature_json, '$.loss_cause_reason_typecode') as loss_cause_reason_typecode,
    json_extract_scalar(ca.feature_json, '$.loss_cause_reason_name') as loss_cause_reason_name,
    json_extract_scalar(ca.feature_json, '$.loss_type_typecode') as loss_type_typecode,
    json_extract_scalar(ca.feature_json, '$.loss_type_name') as loss_type_name
    --json_extract_scalar(ca.feature_json, '$.loss_subcause_typecode') as accident_type_typecode,
    --json_extract_scalar(ca.feature_json, '$.loss_subcause_name') as accident_type_name
    from
    int_claim_activity ca

), final as (
    select * from claim_activity_unpacked

)

select * from final
