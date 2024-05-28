{{
  config(
    materialized = 'table',
    )
}}

with int_claim_stp_assessment as (
    select
    *
    from {{ ref('int_claim_stp_assessment') }}    

), int_claim_automation_degree as (
    select
    *
    from {{ ref('int_claim_automation_degree') }}    

), int_claim_weighted_automation as (
    select
    *
    from {{ ref('int_claim_weighted_automation') }}    

), int_claimlevelamounts as (
    select
    *
    from {{ ref('int_claimlevelamounts') }}    


), join_all as (
    select
    stp.claim_number,
    stp.notificationdate,
    stp.dc_indicator,
    stp.create_ts,
    stp.create_activity,
    stp.close_ts,
    stp.close_activity,
    stp.number_of_manual_activities_in_stp_window,
    stp.health_close_ts,
    stp.health_close_activity,
    stp.claim_count,
    stp.stp_normal_close_detected,
    stp.stp_health_product_override,
    stp.stp_health_product_close_detected,
    stp.stp_close_ts,
    stp.stp_indicator,
    stp.stp_reason,
    stp.reopen_ts,
    stp.stp_reopen,
    int_claim_automation_degree.number_of_automated_activities,
    int_claim_automation_degree.total_number_of_activities,
    int_claim_automation_degree.automation_degree,
    int_claim_weighted_automation.sum_automated_equivalent_duration_sec,
    int_claim_weighted_automation.sum_manual_activity_duration_sec,
    int_claim_weighted_automation.weighted_automation,
    int_claimlevelamounts.subrogation_reserve,
    int_claimlevelamounts.subrogation_payment,
    int_claimlevelamounts.claim_reserve,
    int_claimlevelamounts.claim_payment,
    int_claimlevelamounts.expense_reserve,
    int_claimlevelamounts.expense_payment,
    int_claimlevelamounts.total_amount_balance,
    json_extract_scalar(stp.feature_json, '$.claim_source') as claim_source,
    cast(json_extract_scalar(stp.feature_json, '$.claim_number_of_exposures') as bigint) as claim_number_of_exposures,
    json_extract_scalar(stp.feature_json, '$.line_of_business') as line_of_business,
    json_extract_scalar(stp.feature_json, '$.claim_stplevel') as claim_stplevel,
    {{ convert_string_to_timestamp("json_extract_scalar(stp.feature_json, '$.lossdate')") }} as lossdate,
    {{ convert_string_to_timestamp("json_extract_scalar(stp.feature_json, '$.closedate')") }} as closedate,
    json_extract_scalar(stp.feature_json, '$.lossnotification_method') as lossnotification_method,
    json_extract_scalar(stp.feature_json, '$.claim_closedoutcome') as claim_closedoutcome,
    json_extract_scalar(stp.feature_json, '$.claimstatus_typecode') as claimstatus_typecode,
    json_extract_scalar(stp.feature_json, '$.claimstatus_name') as claimstatus_name,
    json_extract_scalar(stp.feature_json, '$.activity_performer_username') as activity_performer_username,
    json_extract_scalar(stp.feature_json, '$.activity_performer_fullname') as activity_performer_fullname,
    json_extract_scalar(stp.feature_json, '$.claim_assigned_group') as claim_assigned_group,
    json_extract_scalar(stp.feature_json, '$.productcode') as productcode,
    json_extract_scalar(stp.feature_json, '$.productname') as productname,
    json_extract_scalar(stp.feature_json, '$.productgroupcode') as productgroupcode,
    json_extract_scalar(stp.feature_json, '$.productgroupname') as productgroupname,
    json_extract_scalar(stp.feature_json, '$.claim_tier_typecode') as claim_tier_typecode,
    json_extract_scalar(stp.feature_json, '$.claim_tier_name') as claim_tier_name,
    json_extract_scalar(stp.feature_json, '$.loss_cause_typecode') as loss_cause_typecode,
    json_extract_scalar(stp.feature_json, '$.loss_cause_name') as loss_cause_name,
    json_extract_scalar(stp.feature_json, '$.loss_cause_reason_typecode') as loss_cause_reason_typecode,
    json_extract_scalar(stp.feature_json, '$.loss_cause_reason_name') as loss_cause_reason_name,
    json_extract_scalar(stp.feature_json, '$.loss_type_typecode') as loss_type_typecode,
    json_extract_scalar(stp.feature_json, '$.loss_type_name') as loss_type_name,
    json_extract_scalar(stp.feature_json, '$.loss_subcause_typecode') as accident_type_typecode,
    json_extract_scalar(stp.feature_json, '$.loss_subcause_name') as accident_type_name
    from
    int_claim_stp_assessment stp
    left join
    int_claim_automation_degree
    on stp.claim_number = int_claim_automation_degree.claim_number
    left join
    int_claim_weighted_automation
    on stp.claim_number = int_claim_weighted_automation.claim_number
    left join
    int_claimlevelamounts
    on stp.claim_id = int_claimlevelamounts.txclaimprovisionsummary_claim_includingclaimid

), final as (
    select * from join_all
)

select * from final
