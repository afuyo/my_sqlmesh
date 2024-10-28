{{
  config(
    materialized = 'table',
    )
}}

with int_pog_claimcoveragedetails_no as (
    select
    
    claimcoverage_id,
    claimcoverage_identifier,
    claimcoverage_typecode,
    claimcoverage_typename,
    claim_id,
    claim_number,
    claim_source,
    line_of_business,
    claim_stplevel,
    lossdate,
    notificationdate,
    closedate,
    claim_decisionreasondescription,
    claimstatus_code,
    claimstatus_typename,
    lossnotification_method,

    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    total_amount_balance,

    loss_cause_typecode,
    loss_cause_name,
    loss_cause_reason_typecode,
    loss_cause_reason_name,
    loss_type_typecode,
    loss_type_name,
    accident_type_typecode,
    accident_type_name,
    claim_tier_typecode,
    claim_tier_name,

    coverage_number,
    coverage_name,
    productcode,
    productname,
    productgroupcode,
    productgroupname,

    if(policy_unverified = true, 1, 0) policy_unverified,
    if(incidentreport = true, 1, 0) incidentreport,
    if(clonedclaim = true, 1, 0) clonedclaim,
    
    if(clonedclaim_primaryclaim = true, 1, 0) clonedclaim_primaryclaim,
    clonedclaim_claimnumber,

    if(pms_migrated_to_gwno = true, 1, 0) pms_migrated_to_gwno,
    if(gwno_migrated_from_pms = true, 1, 0) gwno_migrated_from_pms,
    migrated_claimnumber,
    migrated_claim_source,

    injurytype_typecode,
    injurytype_name,
    detailedinjurytype_typecode,
    detailedinjurytype_name,
    severitytype_typecode,
    severitytype_name,

    compensabilitydecision_typecode,
    compensabilitydecision_name,

    damagelocation_typecode,
    damagelocation_name,
    damagesource_typecode,
    damagesource_name,
    damagecause_typecode,
    damagecause_name

    from {{ ref('int_pog_claimcoveragedetails_no') }}
    where notificationdate > timestamp '2020-12-31 23:59:59.000'

), final as (
    select * from int_pog_claimcoveragedetails_no
)

select * from final
