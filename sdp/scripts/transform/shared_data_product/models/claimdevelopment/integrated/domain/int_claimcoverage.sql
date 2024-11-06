{{
  config(
    materialized = 'table',
    )
}}

with claimcoveragebase as (
    select
    *
    from {{ ref('int_claimcoveragebase_obt') }}

), claimcoveragelevelamounts as (
    select
    *
    from {{ ref('int_claimcoveragelevelamounts') }}

), claimrole_assignedgroup as (
    select
    *
    from {{ ref('int_claimrole_assignedgroup') }}

), claimrole_assigneduser as (
    select
    *
    from {{ ref('int_claimrole_assigneduser') }}

), claimrole_createuser as (
    select
    *
    from {{ ref('int_claimrole_createuser') }}

), lossoccurrencecategories as (
    select
    *
    from {{ ref('int_lossoccurrencecategories') }}

), coveragetoinsuranceagreement as (
    select
    *
    from {{ ref('int_coveragetoinsuranceagreement') }}

), tripgenexpensetypelist as (
    select
    *
    from {{ ref('int_gwdk_tripgenericexpensetype') }}

), int_gwdk_claim_raw_attributes as (
    select
    *
    from {{ ref('int_gwdk_claim_raw_attributes') }}

), final as (
    select
    claimcoveragebase.claimcoverage_id,
    claimcoveragebase.claimcoverage_identifier,
    claimcoveragebase.claimcoverage_txtypecode,
    claimcoveragebase.claimcoverage_typename,
    claimcoveragebase.txclaimcoveragespecification_txtypecode,
    claimcoveragebase.txclaimcoveragespecification_typename,
    claimcoveragebase.claim_decisionreasondescription,
    claimcoveragebase.claim_effectiveperiodstart,
    claimcoveragebase.claim_effectiveperiodend,
    claimcoveragebase.claim_id,
    claimcoveragebase.claim_identifier,
    claimcoveragebase.claim_source,
    claimcoveragebase.claim_txstplevel,
    claimcoveragebase.claim_txtypecode,
    claimcoveragebase.claim_typename,
    claimcoveragebase.claimstatus_code,
    claimcoveragebase.claimstatus_name,
    claimcoveragebase.claimstatus_txtypecode,
    claimcoveragebase.claimstatus_typename,
    claimcoveragebase.lossnotification_method,
    claimcoveragebase.lossnotification_receptiondatetime,
    claimcoveragebase.lossoccurrence_datetime,
    claimcoveragelevelamounts.subrogation_reserve,
    claimcoveragelevelamounts.subrogation_payment,
    claimcoveragelevelamounts.claim_reserve,
    claimcoveragelevelamounts.claim_payment,
    claimcoveragelevelamounts.expense_reserve,
    claimcoveragelevelamounts.total_amount_balance,
    claimrole_assignedgroup.partyname_fullname claim_assigned_group,
    claimrole_assigneduser.partyname_fullname claim_assigned_user_fullname,
    claimrole_assigneduser.assignedidentifier_identifier claim_assigned_user_username,
    claimrole_createuser.partyname_fullname claim_create_user_fullname,
    claimrole_createuser.assignedidentifier_identifier claim_create_user_username,
    '{'||lossoccurrencecategories.category_json||'}' as feature_json,
    coveragetoinsuranceagreement.coverage_id,
    coveragetoinsuranceagreement.coverage_identifier,
    coveragetoinsuranceagreement.coverage_version,
    coveragetoinsuranceagreement.coverage_effectiveperiodstart,
    coveragetoinsuranceagreement.coverage_effectiveperiodend,
    
    coveragetoinsuranceagreement.coveragespecification_productcode,
    coveragetoinsuranceagreement.coveragespecification_name,
    
    coveragetoinsuranceagreement.object_structuralcomponent_identifier,
    coveragetoinsuranceagreement.product_productspecification_productcode productspecification_productcode,
    coveragetoinsuranceagreement.product_productspecification_name productspecification_name,
    coveragetoinsuranceagreement.productgroup_productspecification_productcode productgroupspecification_productcode,
    coveragetoinsuranceagreement.productgroup_productspecification_name productgroupspecification_name,
    
    coveragetoinsuranceagreement.versionedagreement_insuranceagreement_id,
    coveragetoinsuranceagreement.versionedagreement_insuranceagreement_identifier,
    coveragetoinsuranceagreement.versionedagreement_insuranceagreement_version,
    coveragetoinsuranceagreement.versionedagreement_insuranceagreement_effectiveperiodstart,
    coveragetoinsuranceagreement.versionedagreement_insuranceagreement_effectiveperiodend,
    coveragetoinsuranceagreement.partyroleinagreement_partyroleinagreementkind,
    coveragetoinsuranceagreement.partyname_givenname,
    coveragetoinsuranceagreement.partyname_surname,
    coveragetoinsuranceagreement.partyname_fullname,
    coveragetoinsuranceagreement.assignedidentifier_identifier,
    tripgenexpensetypelist.tripgenexpensetypelist,
    int_gwdk_claim_raw_attributes.falckclaimnumber_tco
    from
    claimcoveragebase
    left join
    claimcoveragelevelamounts
    on claimcoveragebase.claimcoverage_id = claimcoveragelevelamounts.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid
    left join
    claimrole_assignedgroup
    on claimcoveragebase.claim_id = claimrole_assignedgroup.claim_id
    left join
    claimrole_assigneduser
    on claimcoveragebase.claim_id = claimrole_assigneduser.claim_id
    left join
    claimrole_createuser
    on claimcoveragebase.claim_id = claimrole_createuser.claim_id

    left join
    lossoccurrencecategories
    on claimcoveragebase.lossoccurrence_id = lossoccurrencecategories.lossoccurrence_id
    left join
    coveragetoinsuranceagreement
    on claimcoveragebase.claimcoverage_coverage_authorizingagreementcomponentid = coveragetoinsuranceagreement.coverage_id
    left join
    tripgenexpensetypelist
    on claimcoveragebase.claimcoverage_id = tripgenexpensetypelist.claimcoverage_id
    left join
    int_gwdk_claim_raw_attributes
    on claimcoveragebase.claim_id = int_gwdk_claim_raw_attributes.claim_id

)

select * from final
