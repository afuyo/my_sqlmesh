{{
  config(
    materialized = 'table',
    )
}}


with rtp_claim_activity as (
    select
    cast(activity_id as varchar(255)) activity_id,
    cast(ts as timestamp(3)) ts,
    cast(claim_number as varchar(255)) claim_number,
    cast(activity as varchar(255)) activity,
    cast(anonymous_claim_id as varchar(255)) anonymous_claim_id,
    cast(_source_eventtype as varchar(255)) _source_eventtype,
    cast(activity_impact_level as varchar(255)) activity_impact_level,
    cast(claim_source as varchar(255)) claim_source,
    cast(claim_number_of_exposures as varchar(255)) claim_number_of_exposures,
    cast(line_of_business as varchar(255)) line_of_business,
    cast(claim_stplevel as varchar(255)) claim_stplevel,
    cast(notificationdate as timestamp(3)) notificationdate,
    cast(lossdate as timestamp(3)) lossdate,
    cast(claim_closedate as timestamp(3)) claim_closedate,
    cast(lossnotification_method as varchar(255)) lossnotification_method,
    cast(claim_closedoutcome as varchar(255)) claim_closedoutcome,
    cast(claimstatus_typecode as varchar(255)) claimstatus_typecode,
    cast(claimstatus_name as varchar(255)) claimstatus_name,
    cast(claim_createuser_username as varchar(255)) claim_createuser_username,
    cast(claim_createuser_fullname as varchar(255)) claim_createuser_fullname,
    cast(claim_assigneduser_username as varchar(255)) claim_assigneduser_username,
    cast(claim_assigneduser_fullname as varchar(255)) claim_assigneduser_fullname,
    cast(claim_assigned_group as varchar(255)) claim_assigned_group,
    cast(activity_createuser_username as varchar(255)) activity_createuser_username,
    cast(activity_createuser_fullname as varchar(255)) activity_createuser_fullname,
    cast(activity_closeuser_username as varchar(255)) activity_closeuser_username,
    cast(activity_closeuser_fullname as varchar(255)) activity_closeuser_fullname,
    cast(activity_updateuser_username as varchar(255)) activity_updateuser_username,
    cast(activity_updateuser_fullname as varchar(255)) activity_updateuser_fullname,
    cast(activity_assigneduser_username as varchar(255)) activity_assigneduser_username,
    cast(activity_assigneduser_fullname as varchar(255)) activity_assigneduser_fullname,
    cast(activity_assignedbyuser_username as varchar(255)) activity_assignedbyuser_username,
    cast(activity_assignedbyuser_fullname as varchar(255)) activity_assignedbyuser_fullname,
    cast(activity_performer_username as varchar(255)) activity_performer_username,
    cast(activity_performer_fullname as varchar(255)) activity_performer_fullname,
    --cast(activity_assignedgroup as varchar(255)) activity_assignedgroup,
    cast(activity_escalationdate as timestamp(3)) activity_escalationdate,
    cast(activity_assignmentdate as timestamp(3)) activity_assignmentdate,
    cast(activity_targetdate as timestamp(3)) activity_targetdate,
    cast(activity_priority as varchar(255)) activity_priority,
    cast(activity_subject as varchar(255)) activity_subject,
    cast(activity_description as varchar(255)) activity_description,
    cast(activitypattern_subject as varchar(255)) activitypattern_subject,
    cast(activitypattern_targetdays as varchar(255)) activitypattern_targetdays,
    cast(activitypattern_escalationdays as varchar(255)) activitypattern_escalationdays,
    cast(activitypattern_code as varchar(255)) activitypattern_code,
    cast(activity_type_typecode as varchar(255)) activity_type_typecode,
    cast(activity_type_name as varchar(255)) activity_type_name,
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
   from {{ ref('rpt_claim_activity_no') }}

), final as (
    select * from rtp_claim_activity

)

select * from final
