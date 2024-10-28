{{
  config(
    materialized = 'table',
    )
}}


with rpt_pog_claimcoveragedetails_no as (
    select
    cast(claimcoverage_id as varchar(255)) claimcoverage_id,
    cast(claimcoverage_identifier as varchar(255)) claimcoverage_identifier,
    cast(claimcoverage_typecode as varchar(255)) claimcoverage_typecode,
    cast(claimcoverage_typename as varchar(255)) claimcoverage_typename,
    cast(claim_id as varchar(255)) claim_id,
    cast(claim_number as varchar(255)) claim_number,
    cast(claim_source as varchar(255)) claim_source,
    cast(line_of_business as varchar(255)) line_of_business,
    cast(claim_stplevel as varchar(255)) claim_stplevel,
    cast(lossdate as timestamp(3)) lossdate,
    cast(notificationdate as timestamp(3)) notificationdate,
    cast(closedate as timestamp(3)) closedate,
    cast(claim_decisionreasondescription as varchar(255)) claim_decisionreasondescription,
    cast(claimstatus_code as varchar(255)) claimstatus_code,
    cast(claimstatus_typename as varchar(255)) claimstatus_typename,
    cast(lossnotification_method as varchar(255)) lossnotification_method,

    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    total_amount_balance,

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

    cast(coverage_number as varchar(255)) coverage_number,
    cast(coverage_name as varchar(255)) coverage_name,
    cast(productcode as varchar(255)) productcode,
    cast(productname as varchar(255)) productname,
    cast(productgroupcode as varchar(255)) productgroupcode,
    cast(productgroupname as varchar(255)) productgroupname,

    cast(policy_unverified as varchar(255)) policy_unverified,

    cast(incidentreport as varchar(255)) incidentreport,

    cast(clonedclaim as varchar(255)) clonedclaim,
    cast(clonedclaim_primaryclaim as varchar(255)) clonedclaim_primaryclaim,
    cast(clonedclaim_claimnumber as varchar(255)) clonedclaim_claimnumber,

    cast(pms_migrated_to_gwno as varchar(255)) pms_migrated_to_gwno,
    cast(gwno_migrated_from_pms as varchar(255)) gwno_migrated_from_pms,
    cast(migrated_claimnumber as varchar(255)) migrated_claimnumber,
    cast(migrated_claim_source as varchar(255)) migrated_claim_source,

    cast(injurytype_typecode as varchar(255)) injurytype_typecode,
    cast(injurytype_name as varchar(255)) injurytype_name,
    cast(detailedinjurytype_typecode as varchar(255)) detailedinjurytype_typecode,
    cast(detailedinjurytype_name as varchar(255)) detailedinjurytype_name,
    cast(severitytype_typecode as varchar(255)) severitytype_typecode,
    cast(severitytype_name as varchar(255)) severitytype_name,

    cast(compensabilitydecision_typecode as varchar(255)) compensabilitydecision_typecode,
    cast(compensabilitydecision_name as varchar(255)) compensabilitydecision_name,

    cast(damagelocation_typecode as varchar(255)) damagelocation_typecode,
    cast(damagelocation_name as varchar(255)) damagelocation_name,
    cast(damagesource_typecode as varchar(255)) damagesource_typecode,
    cast(damagesource_name as varchar(255)) damagesource_name,
    cast(damagecause_typecode as varchar(255)) damagecause_typecode,
    cast(damagecause_name as varchar(255)) damagecause_name

    from {{ ref('rpt_pog_claimcoveragedetails_no') }}

), final as (
    select * from rpt_pog_claimcoveragedetails_no

)

select * from final
