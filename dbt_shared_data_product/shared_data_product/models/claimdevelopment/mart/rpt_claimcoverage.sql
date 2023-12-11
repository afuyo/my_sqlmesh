{{
  config(
    materialized = 'table',
    )
}}

with claimcoverage as (
    select
    claimcoverage_id  claimcoverage_id,
    claimcoverage_identifier claimcoverage_identifier,
    claimcoverage_txtypecode claimcoverage_txtypecode,
    claimcoverage_typename claimcoverage_typename,
    txclaimcoveragespecification_txtypecode txclaimcoveragespecification_txtypecode,
    txclaimcoveragespecification_typename txclaimcoveragespecification_typename,
    claim_decisionreasondescription claim_decisionreasondescription,
    claim_id claim_id,
    claim_identifier claim_number,
    claim_txmetasource claim_source,
    claim_txstplevel claim_stplevel,
    claim_typename line_of_business,
    claimstatus_txtypecode claimstatus_txtypecode,
    claimstatus_name claimstatus_name,
    claimstatus_typename claimstatus_typename,
    lossoccurrence_datetime lossdate,
    lossnotification_method lossnotification_method,
    lossnotification_receptiondatetime notificationdate,
    claim_effectiveperiodend closedate,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    group_name  group_name,
    feature_json feature_json,
    coverage_id  coverage_id,
    coverage_effectiveperiodstart coverage_effectiveperiodstart,
    coverage_effectiveperiodend coverage_effectiveperiodend,
    coveragespecification_productcode coverage_number,
    coveragespecification_name coverage_name,
    object_identifier object_identifier,
    productspecification_productcode productspecification_productcode,
    productspecification_name productspecification_name,
    productgroupspecification_productcode productgroupspecification_productcode,
    productgroupspecification_name productgroupspecification_name,
    versioned_insuranceagreement_identifier insuranceagreement_identifier,
    versioned_insuranceagreement_version insuranceagreement_version,
    versioned_insuranceagreement_effectiveperiodstart insuranceagreement_effectiveperiodstart,
    versioned_insuranceagreement_effectiveperiodend insuranceagreement_effectiveperiodend,
    partyroleinagreement_typename owner_typename,
    partyname_givenname owner_givenname,
    partyname_surname owner_surname,
    partyname_fullname owner_fullname,
    assignedidentifier_identifier owner_number
    from {{ ref('int_claimcoverage') }}

), final as (
    select * from claimcoverage

)

select * from final
