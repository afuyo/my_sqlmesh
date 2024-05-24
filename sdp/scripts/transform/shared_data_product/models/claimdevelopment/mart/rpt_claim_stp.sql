{{
  config(
    materialized = 'table',
    )
}}

with int_claim_stp as (
    select
    claim_number,
    notificationdate,
    dc_indicator,
    create_ts,
    create_activity,
    --close_ts,
    --close_activity,
    number_of_manual_activities_in_stp_window,
    --health_close_ts,
    --health_close_activity,
    claim_count,
    stp_normal_close_detected,
    stp_health_product_override,
    stp_health_product_close_detected,
    stp_close_ts,
    stp_indicator,
    stp_reason,
    reopen_ts,
    stp_reopen,
    number_of_automated_activities,
    total_number_of_activities,
    automation_degree,
    sum_automated_equivalent_duration_sec,
    sum_manual_activity_duration_sec,
    weighted_automation,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    expense_payment,
    total_amount_balance,
    claim_source,
    claim_number_of_exposures,
    line_of_business,
    claim_stplevel,
    lossdate,
    closedate,
    lossnotification_method,
    claim_closedoutcome,
    claimstatus_typecode,
    claimstatus_name,
    activity_performer_username,
    activity_performer_fullname,
    claim_assigned_group,
    productcode,
    productname,
    productgroupcode,
    productgroupname,
    claim_tier_typecode,
    claim_tier_name,
    loss_cause_typecode,
    loss_cause_name,
    loss_cause_reason_typecode,
    loss_cause_reason_name,
    loss_type_typecode,
    loss_type_name,
    accident_type_typecode,
    accident_type_name
    from {{ ref('int_claim_stp') }}

), final as (
    select * from int_claim_stp

)

select * from final
