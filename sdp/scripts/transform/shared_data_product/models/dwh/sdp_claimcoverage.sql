{{
  config(
    materialized = 'table',
    )
}}


with claimcoverage as (
    select
    cast(claimcoverage_id as varchar(255)) claimcoverage_id,
    cast(claimcoverage_identifier as varchar(255)) claimcoverage_identifier,
    cast(claimcoverage_typecode as varchar(255)) claimcoverage_typecode,
    cast(claimcoverage_typename as varchar(255)) claimcoverage_typename,
    cast(coverage_typecode as varchar(255)) coverage_typecode,
    cast(coverage_typename as varchar(255)) coverage_typename,
    cast(claim_decisionreasondescription as varchar(255)) claim_decisionreasondescription,
    cast(claim_id as varchar(255)) claim_id,
    cast(claim_number as varchar(255)) claim_number,
    cast(claim_source as varchar(255)) claim_source,
    cast(claim_stplevel as varchar(255)) claim_stplevel,
    cast(line_of_business as varchar(255)) line_of_business,
    cast(claimstatus_code as varchar(255)) claimstatus_code,
    cast(claimstatus_typename as varchar(255)) claimstatus_typename,
    cast(claimstatus_name as varchar(255)) claimstatus_name,
    cast(lossdate as timestamp(3)) lossdate,
    cast(lossnotification_method as varchar(255)) lossnotification_method,
    cast(notificationdate as timestamp(3)) notificationdate,
    cast(closedate as timestamp(3)) closedate,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    cast(claim_assigned_group as varchar(255)) claim_assigned_group,
    cast(claim_assigned_user_fullname as varchar(255)) claim_assigned_user_fullname,
    cast(claim_assigned_user_username as varchar(255)) claim_assigned_user_username,
    cast(claim_create_user_fullname as varchar(255)) claim_create_user_fullname,
    cast(claim_create_user_username as varchar(255)) claim_create_user_username,
    cast(loss_cause_typecode as varchar(255)) loss_cause_typecode,
    cast(loss_cause_name as varchar(255)) loss_cause_name,
    cast(loss_cause_reason_typecode as varchar(255)) loss_cause_reason_typecode,
    cast(loss_cause_reason_name as varchar(255)) loss_cause_reason_name,
    cast(loss_type_typecode as varchar(255)) loss_type_typecode,
    cast(loss_type_name as varchar(255)) loss_type_name,
    cast(accident_type_typecode as varchar(255)) accident_type_typecode,
    cast(accident_type_name as varchar(255)) accident_type_name,
    cast(claim_tier_typecode as varchar(255)) claim_tier_typecode,
    cast(claim_tier_name as varchar(255)) claim_tier_name,
    cast(coverage_id as varchar(255)) coverage_id,
    cast(coverage_effectiveperiodstart as timestamp(3)) coverage_effectiveperiodstart,
    cast(coverage_effectiveperiodend as timestamp(3)) coverage_effectiveperiodend,
    cast(coverage_number as varchar(255)) coverage_number,
    cast(coverage_name as varchar(255)) coverage_name,
    cast(object_identifier as varchar(255)) object_identifier,
    cast(productcode as varchar(255)) productcode,
    cast(productname as varchar(255)) productname,
    cast(productgroupcode as varchar(255)) productgroupcode,
    cast(productgroupname as varchar(255)) productgroupname,
    cast(insuranceagreement_identifier as varchar(255)) insuranceagreement_identifier,
    cast(insuranceagreement_version as varchar(255)) insuranceagreement_version,
    cast(insuranceagreement_effectiveperiodstart as timestamp(3)) insuranceagreement_effectiveperiodstart,
    cast(insuranceagreement_effectiveperiodend as timestamp(3)) insuranceagreement_effectiveperiodend,
    cast(owner_givenname as varchar(255)) owner_givenname,
    cast(owner_surname as varchar(255)) owner_surname,
    cast(owner_fullname as varchar(255)) owner_fullname,
    cast(owner_number as varchar(255)) owner_number,
    cast(tripgenexpensetypelist as varchar(255)) tripgenexpensetypelist,
    cast(falckclaimnumber_tco as varchar(255)) falckclaimnumber_tco,
    from {{ ref('rpt_claimcoverage') }}

), final as (
    select * from claimcoverage

)

select * from final
