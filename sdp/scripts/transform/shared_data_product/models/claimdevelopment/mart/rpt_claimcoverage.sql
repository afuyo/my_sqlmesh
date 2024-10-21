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
    claim_source claim_source,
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
    claim_assigned_group,
    claim_assigned_user_fullname,
    claim_assigned_user_username,
    claim_create_user_fullname,
    claim_create_user_username,
    json_value(feature_json, 'strict $.loss_cause_typecode') as loss_cause_typecode,
    json_value(feature_json, 'strict $.loss_cause_name') as loss_cause_name,
    json_value(feature_json, 'strict $.loss_cause_reason_typecode') as loss_cause_reason_typecode,
    json_value(feature_json, 'strict $.loss_cause_reason_name') as loss_cause_reason_name,
    json_value(feature_json, 'strict $.loss_type_typecode') as loss_type_typecode,
    json_value(feature_json, 'strict $.loss_type_name') as loss_type_name,
    json_value(feature_json, 'strict $.loss_subcause_typecode') as accident_type_typecode,
    json_value(feature_json, 'strict $.loss_subcause_name') as accident_type_name,
    json_value(feature_json, 'strict $.claim_tier_typecode') as claim_tier_typecode,
    json_value(feature_json, 'strict $.claim_tier_name') as claim_tier_name,
    coverage_id  coverage_id,
    {{ convert_string_to_timestamp('coverage_effectiveperiodstart') }} as coverage_effectiveperiodstart,
    {{ convert_string_to_timestamp('coverage_effectiveperiodend') }} as coverage_effectiveperiodend,
    coveragespecification_productcode coverage_number,
    coveragespecification_name coverage_name,
    object_structuralcomponent_identifier object_identifier,
    productspecification_productcode productcode,
    productspecification_name productname,
    productgroupspecification_productcode productgroupcode,
    productgroupspecification_name productgroupname,
    versionedagreement_insuranceagreement_identifier insuranceagreement_identifier,
    versionedagreement_insuranceagreement_version insuranceagreement_version,
    {{ convert_string_to_timestamp('versionedagreement_insuranceagreement_effectiveperiodstart') }} as insuranceagreement_effectiveperiodstart,
    {{ convert_string_to_timestamp('versionedagreement_insuranceagreement_effectiveperiodend') }} as insuranceagreement_effectiveperiodend,
    partyname_givenname owner_givenname,
    partyname_surname owner_surname,
    partyname_fullname owner_fullname,
    assignedidentifier_identifier owner_number,
    tripgenexpensetypelist,
    falckclaimnumber_tco
    from {{ ref('int_claimcoverage') }}

), final as (
    select * from claimcoverage

)

select * from final
