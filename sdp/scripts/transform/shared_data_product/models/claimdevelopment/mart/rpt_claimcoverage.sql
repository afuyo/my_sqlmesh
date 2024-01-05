{{
  config(
    materialized = 'table',
    )
}}

with claimcoverage as (
    select
    claimcoverage_id  claimcoverage_id,
    claimcoverage_identifier claimcoverage_identifier,
    claimcoverage_txtypecode claimcoverage_typecode,
    claimcoverage_typename claimcoverage_typename,
    txclaimcoveragespecification_txtypecode coverage_typecode,
    txclaimcoveragespecification_typename coverage_typename,
    claim_decisionreasondescription claim_decisionreasondescription,
    claim_id claim_id,
    claim_identifier claim_number,
    claim_txmetasource claim_source,
    claim_txstplevel claim_stplevel,
    claim_typename line_of_business,
    claimstatus_txtypecode claimstatus_code,
    claimstatus_typename claimstatus_typename,
    claimstatus_name claimstatus_name,
    {{ convert_string_to_timestamp('lossoccurrence_datetime') }} as lossdate,
    lossnotification_method lossnotification_method,
    {{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as notificationdate,
    {{ convert_string_to_timestamp('claim_effectiveperiodend') }} as closedate,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    group_name  claim_assigned_group,
    json_value(feature_json, 'lax $."Loss Cause".txtypecode') as losscause_typecode,
    json_value(feature_json, 'lax $."Loss Cause".name') as losscause_name,
    json_value(feature_json, 'lax $."Loss Cause Reason".txtypecode') as losscausereason_typecode,
    json_value(feature_json, 'lax $."Loss Cause Reason".name') as losscausereason_name,
    json_value(feature_json, 'lax $."Loss Type".txtypecode') as losstype_typecode,
    json_value(feature_json, 'lax $."Loss Type".name') as losstype_name,
    json_value(feature_json, 'lax $."Loss Subcause".txtypecode') as accidenttype_typecode,
    json_value(feature_json, 'lax $."Loss Subcause".name') as accidenttype_name,
    json_value(feature_json, 'lax $."Claim Tier".txtypecode') as claimtier_typecode,
    json_value(feature_json, 'lax $."Claim Tier".name') as claimtier_name,
    coverage_id  coverage_id,
    {{ convert_string_to_timestamp('coverage_effectiveperiodstart') }} as coverage_effectiveperiodstart,
    {{ convert_string_to_timestamp('coverage_effectiveperiodend') }} as coverage_effectiveperiodend,
    coveragespecification_productcode coverage_number,
    coveragespecification_name coverage_name,
    object_identifier object_identifier,
    productspecification_productcode productcode,
    productspecification_name productname,
    productgroupspecification_productcode productgroupcode,
    productgroupspecification_name productgroupname,
    versioned_insuranceagreement_identifier insuranceagreement_identifier,
    versioned_insuranceagreement_version insuranceagreement_version,
    {{ convert_string_to_timestamp('versioned_insuranceagreement_effectiveperiodstart') }} as insuranceagreement_effectiveperiodstart,
    {{ convert_string_to_timestamp('versioned_insuranceagreement_effectiveperiodend') }} as insuranceagreement_effectiveperiodend,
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
