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

    versionedagreement_insuranceagreement_version insuranceagreement_version,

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

), int_gwno_migrated_claims as (
    select
    *
    from {{ ref('int_gwno_migrated_claims') }}
    where claim_txmetasource = 'GWNO' 
    and txclaimidentifier_txmetasource = 'PMS'


), pms_migrated_to_gwno as (
    select
    distinct 
    txclaimidentifier_id
    from {{ ref('int_gwno_migrated_claims') }}
    where claim_txmetasource = 'GWNO' 
    and txclaimidentifier_txmetasource = 'PMS'    

), int_gwno_policy as (
    select
    claim_id,
    policynumber,
    productnumber_tco
    from {{ ref('int_gwno_policy') }}

), int_gwno_coveragepolicy as (
    select
    *
    from {{ ref('int_gwno_coveragepolicy') }}
    
), int_gwno_injury as (
    select
    *
    from {{ ref('int_gwno_injury') }}    

), int_gwno_compensabilitydecision as (
    select
    *
    from {{ ref('int_gwno_compensabilitydecision') }}

), int_gwno_damagespecification as (
    select
    *
    from {{ ref('int_gwno_damagespecification') }}

), int_clonedpetclaims as (
    select
    *
    from {{ ref('int_clonedpetclaims') }}


), final as (
    select
    int_claimcoverage.claimcoverage_id,
    int_claimcoverage.claimcoverage_identifier,
    int_claimcoverage.claimcoverage_typecode,
    int_claimcoverage.claimcoverage_typename,
    int_claimcoverage.claim_id,
    int_claimcoverage.claim_number,
    int_claimcoverage.claim_source,
    int_claimcoverage.line_of_business,
    int_claimcoverage.claim_stplevel,
    int_claimcoverage.lossdate,
    int_claimcoverage.notificationdate,
    int_claimcoverage.closedate,
    int_claimcoverage.claim_decisionreasondescription,
    int_claimcoverage.claimstatus_code,
    int_claimcoverage.claimstatus_typename,
    int_claimcoverage.lossnotification_method,

    int_claimcoverage.subrogation_reserve,
    int_claimcoverage.subrogation_payment,
    int_claimcoverage.claim_reserve,
    int_claimcoverage.claim_payment,
    int_claimcoverage.expense_reserve,
    int_claimcoverage.total_amount_balance,

    int_claimcoverage.loss_cause_typecode,
    int_claimcoverage.loss_cause_name,
    int_claimcoverage.loss_cause_reason_typecode,
    int_claimcoverage.loss_cause_reason_name,
    int_claimcoverage.loss_type_typecode,
    int_claimcoverage.loss_type_name,
    int_claimcoverage.accident_type_typecode,
    int_claimcoverage.accident_type_name,
    int_claimcoverage.claim_tier_typecode,
    int_claimcoverage.claim_tier_name,

    --int_claimcoverage.insuranceagreement_version,
    if(int_claimcoverage.coverage_number is not null, int_claimcoverage.coverage_number, int_gwno_coveragepolicy.policysystemid) as coverage_number,
    int_claimcoverage.coverage_name,
    if(int_claimcoverage.productcode is not null, int_claimcoverage.productcode, int_gwno_policy.productnumber_tco) as productcode,
    int_claimcoverage.productname,
    int_claimcoverage.productgroupcode,
    int_claimcoverage.productgroupname,

    if(upper(int_gwno_policy.policynumber) = 'UNVERIFIED', true, false) as policy_unverified,

    --int_gwno_policy.productnumber_tco,
    --int_gwno_policy.policynumber,

    --int_gwno_coveragepolicy.objektnr_tco,
    --int_gwno_coveragepolicy.productsequencenumber_tno,
    --int_gwno_coveragepolicy.stednr_tco,
    --int_gwno_coveragepolicy.modulenr_tno,
    --int_gwno_coveragepolicy.customertype_tco,
    --int_gwno_coveragepolicy.policysystemid,

    if(claim_source = 'GWNO', int_gwno_claim_raw_attributes.incidentreport, if(claim_source = 'PMS' and claimstatus_code ='NO', true, false)) as incidentreport,
    --int_gwno_claim_raw_attributes.incidentreport,

    int_gwno_claim_raw_attributes.clonedclaim_ext clonedclaim,
    int_clonedpetclaims.primaryclaim clonedclaim_primaryclaim,
    int_clonedpetclaims.primaryclaimnumber clonedclaim_claimnumber,

    if(pms_migrated_to_gwno.txclaimidentifier_id is not null, true, false) as pms_migrated_to_gwno,
    if(int_gwno_migrated_claims.txclaimidentifier_identifier is not null, true, false) as gwno_migrated_from_pms,
    int_gwno_migrated_claims.txclaimidentifier_identifier migrated_claimnumber,
    int_gwno_migrated_claims.txclaimidentifier_txmetasource migrated_claim_source,

    int_gwno_injury.injurytype_typecode,
    int_gwno_injury.injurytype_name,
    int_gwno_injury.detailedinjurytype_typecode,
    int_gwno_injury.detailedinjurytype_name,
    int_gwno_injury.severitytype_typecode,
    int_gwno_injury.severitytype_name,

    int_gwno_compensabilitydecision.compensabilitydecision_typecode,
    int_gwno_compensabilitydecision.compensabilitydecision_name,

    int_gwno_damagespecification.damagelocation_typecode,
    int_gwno_damagespecification.damagelocation_name,
    int_gwno_damagespecification.damagesource_typecode,
    int_gwno_damagespecification.damagesource_name,
    int_gwno_damagespecification.damagecause_typecode,
    int_gwno_damagespecification.damagecause_name

    from
    int_claimcoverage

    left join
    int_gwno_claim_raw_attributes
    on int_claimcoverage.claim_id = int_gwno_claim_raw_attributes.claim_id 

    left join
    int_gwno_migrated_claims
    on int_claimcoverage.claim_id = int_gwno_migrated_claims.claim_id

    left join
    pms_migrated_to_gwno
    on int_claimcoverage.claim_id = pms_migrated_to_gwno.txclaimidentifier_id

    left join
    int_gwno_policy  
    on int_claimcoverage.claim_id = int_gwno_policy.claim_id  

    left join
    int_gwno_coveragepolicy  
    on int_claimcoverage.claimcoverage_id = int_gwno_coveragepolicy.claimcoverage_id  

    left join
    int_gwno_injury 
    on int_claimcoverage.claimcoverage_id = int_gwno_injury.claimcoverage_id

    left join
    int_gwno_compensabilitydecision  
    on int_claimcoverage.claim_id = int_gwno_compensabilitydecision.claim_id  

    left join
    int_gwno_damagespecification  
    on int_claimcoverage.claim_id = int_gwno_damagespecification.claim_id  

    left join
    int_clonedpetclaims
    on int_claimcoverage.claim_id = int_clonedpetclaims.claim_id  


)

select * from final
