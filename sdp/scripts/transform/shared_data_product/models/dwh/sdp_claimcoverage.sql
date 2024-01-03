{{
  config(
    materialized = 'table',
    )
}}

with claimcoverage as (
    select
    cast(claimcoverage_id as varchar(255)) claimcoverage_id,
    cast(claimcoverage_identifier as varchar(255)) claimcoverage_identifier,
    cast(claimcoverage_txtypecode as varchar(255)) claimcoverage_txtypecode,
    cast(claimcoverage_typename as varchar(255)) claimcoverage_typename,
    cast(txclaimcoveragespecification_txtypecode as varchar(255)) txclaimcoveragespecification_txtypecode,
    cast(txclaimcoveragespecification_typename as varchar(255)) txclaimcoveragespecification_typename,
    cast(claim_decisionreasondescription as varchar(255)) claim_decisionreasondescription,
    cast(claim_id as varchar(255)) claim_id,
    cast(claim_number as varchar(255)) claim_number,
    cast(claim_source as varchar(255)) claim_source,
    cast(claim_stplevel as varchar(255)) claim_stplevel,
    cast(line_of_business as varchar(255)) line_of_business,
    cast(claimstatus_txtypecode as varchar(255)) claimstatus_txtypecode,
    cast(claimstatus_name as varchar(255)) claimstatus_name,
    cast(claimstatus_typename as varchar(255)) claimstatus_typename,
    cast(lossdate as varchar(255)) lossdate,
    cast(lossnotification_method as varchar(255)) lossnotification_method,
    cast(notificationdate as varchar(255)) notificationdate,
    cast(closedate as varchar(255)) closedate,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    cast(group_name as varchar(255)) group_name,
    cast(feature_json as varchar(5000)) feature_json,
    cast(coverage_id as varchar(255)) coverage_id,
    cast(coverage_effectiveperiodstart as varchar(255)) coverage_effectiveperiodstart,
    cast(coverage_effectiveperiodend as varchar(255)) coverage_effectiveperiodend,
    cast(coverage_number as varchar(255)) coverage_number,
    cast(coverage_name as varchar(255)) coverage_name,
    cast(object_identifier as varchar(255)) object_identifier,
    cast(productspecification_productcode as varchar(255)) productspecification_productcode,
    cast(productspecification_name as varchar(255)) productspecification_name,
    cast(productgroupspecification_productcode as varchar(255)) productgroupspecification_productcode,
    cast(productgroupspecification_name as varchar(255)) productgroupspecification_name,
    cast(insuranceagreement_identifier as varchar(255)) insuranceagreement_identifier,
    cast(insuranceagreement_version as varchar(255)) insuranceagreement_version,
    cast(insuranceagreement_effectiveperiodstart as varchar(255)) insuranceagreement_effectiveperiodstart,
    cast(insuranceagreement_effectiveperiodend as varchar(255)) insuranceagreement_effectiveperiodend,
    cast(owner_typename as varchar(255)) owner_typename,
    cast(owner_givenname as varchar(255)) owner_givenname,
    cast(owner_surname as varchar(255)) owner_surname,
    cast(owner_fullname as varchar(255)) owner_fullname,
    cast(owner_number as varchar(255)) owner_number
    from {{ ref('rpt_claimcoverage') }}

), final as (
    select * from claimcoverage

)

select * from final
