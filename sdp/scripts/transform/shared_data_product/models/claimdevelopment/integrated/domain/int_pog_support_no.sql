{{
  config(
    materialized = 'table',
    )
}}

with int_claimcoverage as (
    select
    distinct
    claimcoverage_id,
    claimcoverage_identifier,
    claimcoverage_txtypecode claimcoverage_typecode,
    claimcoverage_typename,
    claim_id,
    claim_identifier claim_number,
    claim_source,
    claim_typename line_of_business,
    claim_txstplevel claim_stplevel,
    {{ convert_string_to_timestamp('lossoccurrence_datetime') }} as lossdate,
    {{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as notificationdate,
    {{ convert_string_to_timestamp('claim_effectiveperiodend') }} as closedate,
    claim_decisionreasondescription,
    claimstatus_txtypecode claimstatus_code,
    claimstatus_typename claimstatus_typename,
    lossnotification_method,

    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    total_amount_balance,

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

    coverage_id,
    coverage_identifier,
    coverage_version,

    coveragespecification_productcode coverage_number,
    coveragespecification_name coverage_name,
    productspecification_productcode productcode,
    productspecification_name productname,
    productgroupspecification_productcode productgroupcode,
    productgroupspecification_name productgroupname

    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO', 'PMS')

), int_gwno_claim_raw_attributes as (
    select
    *
    from {{ ref('int_gwno_claim_raw_attributes') }}


), int_gwno_subrogation as (
    select
    *
    from {{ ref('int_gwno_subrogation') }}

), int_gwno_partialdenialreason as (
    select
    *
    from {{ ref('int_gwno_partialdenialreason') }}

), int_gwno_fulldenialreason as (
    select
    *
    from {{ ref('int_gwno_fulldenialreason') }}

), int_gwno_migrated_claims as (
    select
    *
    from {{ ref('int_gwno_migrated_claims') }}

), int_gwno_injury as (
    select
    *
    from {{ ref('int_gwno_injury') }}

), int_gwno_policy as (
    select
    claim_id,
    policynumber,
    productnumber_tco
    from {{ ref('int_gwno_policy') }}

), int_gwno_compensabilitydecision as (
    select
    *
    from {{ ref('int_gwno_compensabilitydecision') }}

), final as (
    select
    int_claimcoverage.*,

    int_gwno_claim_raw_attributes.incidentreport,

    int_gwno_subrogation.adverseparty_tco_name,
    int_gwno_subrogation.subrogation_typecode,
    int_gwno_subrogation.subrogation_name,
    
    int_gwno_partialdenialreason.partialdenialreason_typecode,
    int_gwno_partialdenialreason.partialdenialreason_name,

    int_gwno_fulldenialreason.fulldenialreason_typecode,
    int_gwno_fulldenialreason.fulldenialreason_name,

    int_gwno_migrated_claims.txclaimidentifier_identifier,
    int_gwno_migrated_claims.txclaimidentifier_txmetasource,

    int_gwno_injury.injurytype_typecode,
    int_gwno_injury.injurytype_name,
    int_gwno_injury.detailedinjurytype_typecode,
    int_gwno_injury.detailedinjurytype_name,
    int_gwno_injury.severitytype_typecode,
    int_gwno_injury.severitytype_name,

    int_gwno_compensabilitydecision.compensabilitydecision_typecode,
    int_gwno_compensabilitydecision.compensabilitydecision_name,

    int_gwno_policy.productnumber_tco,
    int_gwno_policy.policynumber,

    int_gwno_coveragepolicy.objektnr_tco,
    int_gwno_coveragepolicy.productsequencenumber_tno,
    int_gwno_coveragepolicy.stednr_tco,
    int_gwno_coveragepolicy.modulenr_tno,
    int_gwno_coveragepolicy.customertype_tco,
    int_gwno_coveragepolicy.policysystemid

    from
    int_claimcoverage
    left join
    int_gwno_subrogation 
    on int_claimcoverage.claim_id = int_gwno_subrogation.claim_id

    left join
    int_gwno_claim_raw_attributes
    on int_claimcoverage.claim_id = int_gwno_claim_raw_attributes.claim_id 

    left join
    int_gwno_partialdenialreason  
    on int_claimcoverage.claim_id = int_gwno_partialdenialreason.claim_id

    left join
    int_gwno_fulldenialreason  
    on int_claimcoverage.claim_id = int_gwno_fulldenialreason.claim_id

    left join
    int_gwno_migrated_claims
    on int_claimcoverage.claim_id = int_gwno_migrated_claims.claim_id

    left join
    int_gwno_injury 
    on int_claimcoverage.claim_id = int_gwno_injury.claim_id

    left join
    int_gwno_compensabilitydecision  
    on int_claimcoverage.claim_id = int_gwno_compensabilitydecision.claim_id    

    left join
    int_gwno_policy  
    on int_claimcoverage.claim_id = int_gwno_policy.claim_id  

    left join
    int_gwno_coveragepolicy  
    on int_claimcoverage.claimcoverage_id = int_gwno_coveragepolicy.claimcoverage_id  

)

select * from final
