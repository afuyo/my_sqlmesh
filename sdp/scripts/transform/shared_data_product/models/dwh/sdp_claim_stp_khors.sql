{{
  config(
    materialized = 'table',
    )
}}

with rpt_claim_stp as (
    select
    cast(claim_number as varchar(255)) claim_number,
    cast(notificationdate as timestamp(3)) notificationdate,
    dc_indicator,
    cast(create_ts as varchar(255)) create_ts,
    cast(create_activity as varchar(255)) create_activity,
    number_of_manual_activities_in_stp_window,
    claim_count,
    stp_normal_close_detected,
    stp_health_product_override,
    stp_health_product_close_detected,
    cast(stp_close_ts as varchar(255)) stp_close_ts,
    stp_indicator,
    cast(stp_reason as varchar(255)) stp_reason,
    cast(reopen_ts as varchar(255)) reopen_ts,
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
    total_amount_balance,
    cast(claim_source as varchar(255)) claim_source,
    claim_number_of_exposures,
    cast(line_of_business as varchar(255)) line_of_business,
    cast(claim_stplevel as varchar(255)) claim_stplevel,
    cast(lossdate as timestamp(3)) lossdate,
    cast(closedate as timestamp(3)) closedate,
    cast(lossnotification_method as varchar(255)) lossnotification_method,
    cast(claim_closedoutcome as varchar(255)) claim_closedoutcome,
    cast(claimstatus_typecode as varchar(255)) claimstatus_typecode,
    cast(claimstatus_name as varchar(255)) claimstatus_name,
    cast(activity_performer_username as varchar(255)) activity_performer_username,
    cast(activity_performer_fullname as varchar(255)) activity_performer_fullname,
    cast(claim_assigned_group as varchar(255)) claim_assigned_group,
    cast(productcode as varchar(255)) productcode,
    cast(productname as varchar(255)) productname,
    cast(productgroupcode as varchar(255)) productgroupcode,
    cast(productgroupname as varchar(255)) productgroupname,
    cast(claim_tier_typecode as varchar(255)) claim_tier_typecode,
    cast(claim_tier_name as varchar(255)) claim_tier_name,
    cast(loss_cause_typecode as varchar(255)) loss_cause_typecode,
    cast(loss_cause_name as varchar(255)) loss_cause_name,
    cast(loss_cause_reason_typecode as varchar(255)) loss_cause_reason_typecode,
    cast(loss_cause_reason_name as varchar(255)) loss_cause_reason_name,
    cast(loss_type_typecode as varchar(255)) loss_type_typecode,
    cast(loss_type_name as varchar(255)) loss_type_name,
    cast(accident_type_typecode as varchar(255)) accident_type_typecode,
    cast(accident_type_name as varchar(255)) accident_type_name	
    from {{ ref('rpt_claim_stp') }}

), final as (
    select * from rpt_claim_stp

)

select * from final
