{{
  config(
    materialized = 'table',
    )
}}

with claimcoveragebase as (
    select
    *
    from {{ ref('int_claimcoveragebase') }}

), claimcoveragelevelamounts as (
    select
    *
    from {{ ref('int_claimcoveragelevelamounts') }}

), claimrole_assignedgroup as (
    select
    *
    from {{ ref('int_claimrole_assignedgroup') }}

), lossoccurrencecategories as (
    select
    *
    from {{ ref('int_lossoccurrencecategories') }}

), coveragetoinsuranceagreement as (
    select
    *
    from {{ ref('int_coveragetoinsuranceagreement') }}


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
    claimrole_assignedgroup.partyroleinclaim_partyroleinclaimkind,
    claimrole_assignedgroup.partyroleinclaim_typename,
    claimrole_assignedgroup.party_partykind,
    claimrole_assignedgroup.partyname_fullname group_name,
    '{'||lossoccurrencecategories.category_json||'}' as feature_json,
    coveragetoinsuranceagreement.coverage_id,
    coveragetoinsuranceagreement.coverage_identifier,
    coveragetoinsuranceagreement.coverage_version,
    coveragetoinsuranceagreement.coverage_effectiveperiodend,
    coveragetoinsuranceagreement.coverage_effectiveperiodstart,
    --coveragetoinsuranceagreement.coverage_txmetasource,
    coveragetoinsuranceagreement.coveragespecification_name,
    coveragetoinsuranceagreement.coveragespecification_productcode,
    coveragetoinsuranceagreement.object_identifier,
    coveragetoinsuranceagreement.productspecification_name,
    coveragetoinsuranceagreement.productspecification_productcode,
    coveragetoinsuranceagreement.productgroupspecification_name,
    coveragetoinsuranceagreement.productgroupspecification_productcode,
    coveragetoinsuranceagreement.versioned_insuranceagreement_identifier,
    coveragetoinsuranceagreement.versioned_insuranceagreement_version,
    coveragetoinsuranceagreement.versioned_insuranceagreement_effectiveperiodend,
    coveragetoinsuranceagreement.versioned_insuranceagreement_effectiveperiodstart,
    --coveragetoinsuranceagreement.partyroleinagreement_partyroleinagreementkind,
    coveragetoinsuranceagreement.partyroleinagreement_typename,
    coveragetoinsuranceagreement.partyname_givenname,
    coveragetoinsuranceagreement.partyname_surname,
    coveragetoinsuranceagreement.partyname_fullname,
    coveragetoinsuranceagreement.assignedidentifier_identifier
    --coveragetoinsuranceagreement.partyname_txmetasource
    from
    claimcoveragebase
    left join
    claimcoveragelevelamounts
    on claimcoveragebase.claimcoverage_id = claimcoveragelevelamounts.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid
    left join
    claimrole_assignedgroup
    on claimcoveragebase.claim_id = claimrole_assignedgroup.claim_id
    left join
    lossoccurrencecategories
    on claimcoveragebase.lossoccurrence_id = lossoccurrencecategories.lossoccurrence_id
    left join
    coveragetoinsuranceagreement
    on claimcoveragebase.claimcoverage_coverage_authorizingagreementcomponentid = coveragetoinsuranceagreement.coverage_id


)

select * from final
