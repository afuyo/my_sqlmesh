{{
  config(
    materialized = 'table',
    )
}}

with int_claimcoverage as (
    select
    distinct
    claim_id,
    claim_identifier,
    claimstatus_code,
    claimstatus_name,
    claimstatus_txtypecode,
    claimstatus_typename,
    coverage_id,
    versionedagreement_insuranceagreement_id,
    lossnotification_method lossnotification_method,    
    claim_decisionreasondescription,
    json_value(feature_json, 'strict $.loss_cause_typecode') as loss_cause_typecode,
    json_value(feature_json, 'strict $.loss_cause_name') as loss_cause_name,
    json_value(feature_json, 'strict $.loss_type_typecode') as loss_type_typecode,
    json_value(feature_json, 'strict $.loss_type_name') as loss_type_name,
    {{ convert_string_to_timestamp('lossoccurrence_datetime') }} as lossdate,
    {{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as notificationdate,
    {{ convert_string_to_timestamp('claim_effectiveperiodend') }} as closedate,

    productspecification_productcode productcode,
    productspecification_name productname,
    productgroupspecification_productcode productgroupcode,
    productgroupspecification_name productgroupname,

    claim_assigned_user_username,
    claim_assigned_group,
    claim_assigned_user_fullname,
    versionedagreement_insuranceagreement_identifier insuranceagreement_identifier

    from {{ ref('int_claimcoverage') }}
    where claim_source = 'GWNO'
    and coverage_id is not null

), int_insuranceagreementrole_owner as (
    select
    insuranceagreement_id,
    partyroleinagreement_partyroleinagreementkind,
    party_partykind,
    partyname_fullname,
    partyname_givenname,
    partyname_surname,
    assignedidentifier_identifier
    from {{ ref('int_insuranceagreementrole_owner') }}

), int_claimrole_maincontact as (
    select
    int_claimrole_maincontact.claim_id,
    int_claimrole_maincontact.party_id,
    int_claimrole_maincontact.partyroleinclaim_typename,
    int_claimrole_maincontact.partyname_fullname,
    int_claimrole_maincontact.partyname_givenname,
    int_claimrole_maincontact.partyname_surname,
    int_claimrole_maincontact.assignedidentifier_identifier,
    int_claimrole_maincontact.party_partykind
    from {{ ref('int_claimrole_maincontact') }}

), int_party_contactmethods_email as (
    select
    contactmethod_party_preferringpartyid,
    uniformresourcelocator_identifier
    from {{ ref('int_party_contactmethods') }}
    where contactmethod_txglobaltypename = 'Email'

), int_party_contactmethods_mobile as (
    select
    contactmethod_party_preferringpartyid,
    telephonenumber_identifier
    from {{ ref('int_party_contactmethods') }}
    where contactmethod_txglobaltypename = 'Mobile Phone Contact'

), int_gwno_claim_raw_attributes as (
    select
    claim_id,
    stoptms_ext,
    incidentreport,
    clonedclaim_ext
    from {{ ref('int_gwno_claim_raw_attributes') }}

), reopen_activity as (
    select
    distinct
    anonymous_claim_id,
    claim_number,
    activity
    from {{ ref('int_claim_activity_no') }}
    where activity = 'Gjenåpnet'

), customer_process_complete as (
    select
    distinct
    anonymous_claim_id,
    claim_number,
    min(ts) customer_process_complete
    from {{ ref('int_claim_activity_no') }}
    where upper(json_extract_scalar(feature_json, '$.activity_description')) like '%AVSLUTTET MOT%'
    group by 1,2

), int_gwno_policy as (
    select
    *
    from {{ ref('int_gwno_policy') }}    

), int_gwno_migrated_claims as (
    select
    *
    from {{ ref('int_gwno_migrated_claims') }}    
), int_claim_stp_assessment as (
    select
    claim_id,
    stp_indicator
    from {{ ref('int_claim_stp_assessment') }}  


), final as (
    select 
    int_claimcoverage.claim_identifier,
    int_claimcoverage.claimstatus_typename,
    int_claimcoverage.lossdate,
    int_claimcoverage.notificationdate,
    int_claimcoverage.closedate,
    customer_process_complete.customer_process_complete,
    least(coalesce(customer_process_complete.customer_process_complete, int_claimcoverage.closedate), coalesce(int_claimcoverage.closedate, customer_process_complete.customer_process_complete)) first_closedate,

    int_claimcoverage.lossnotification_method,
    int_claimcoverage.claim_decisionreasondescription,
    int_claimcoverage.loss_cause_typecode,
    int_claimcoverage.loss_cause_name,
    int_claimcoverage.loss_type_typecode,
    int_claimcoverage.loss_type_name,

    int_claimcoverage.productcode,
    int_claimcoverage.productname,
    int_claimcoverage.productgroupcode,
    int_claimcoverage.productgroupname,

    int_claimcoverage.claim_assigned_user_username,
    int_claimcoverage.claim_assigned_user_fullname,
    int_claimcoverage.claim_assigned_group,

    insuranceagreement_identifier,

    int_insuranceagreementrole_owner.party_partykind owner_partykind,
    int_insuranceagreementrole_owner.partyname_fullname owner_fullname,
    int_insuranceagreementrole_owner.partyname_givenname owner_givenname,
    int_insuranceagreementrole_owner.partyname_surname owner_surname,
    int_insuranceagreementrole_owner.assignedidentifier_identifier owner_customernumber,

    int_claimrole_maincontact.party_partykind maincontact_partykind,
    int_claimrole_maincontact.partyname_fullname maincontact_fullname,
    int_claimrole_maincontact.partyname_givenname maincontact_givename,
    int_claimrole_maincontact.partyname_surname maincontact_surname,
    int_claimrole_maincontact.assignedidentifier_identifier maincontact_customernumber,
    int_party_contactmethods_email.uniformresourcelocator_identifier email,
    int_party_contactmethods_mobile.telephonenumber_identifier telephone,
    int_gwno_claim_raw_attributes.stoptms_ext,
    int_gwno_claim_raw_attributes.incidentreport,
    int_gwno_claim_raw_attributes.clonedclaim_ext,
    int_gwno_policy.policytype_typecode,
    int_gwno_policy.policytype_name,
    int_gwno_policy.brandid_ext,

    int_gwno_migrated_claims.txclaimidentifier_identifier migrated_claimnumber,
    int_gwno_migrated_claims.txclaimidentifier_txmetasource migrated_claim_source,

    int_claim_stp_assessment.stp_indicator

    from int_claimcoverage
    inner join
    int_claimrole_maincontact 
    on int_claimcoverage.claim_id = int_claimrole_maincontact.claim_id
    left join 
    int_party_contactmethods_email
    on int_claimrole_maincontact.party_id = int_party_contactmethods_email.contactmethod_party_preferringpartyid 
    left join
    int_party_contactmethods_mobile
    on int_claimrole_maincontact.party_id = int_party_contactmethods_mobile.contactmethod_party_preferringpartyid
    left join
    int_gwno_claim_raw_attributes 
    on int_claimcoverage.claim_id = int_gwno_claim_raw_attributes.claim_id
    left join
    reopen_activity
    on int_claimcoverage.claim_id = reopen_activity.anonymous_claim_id
    and reopen_activity.activity is null
    left join
    int_gwno_policy
    on int_claimcoverage.claim_id = int_gwno_policy.claim_id
    left join
    int_gwno_migrated_claims
    on int_claimcoverage.claim_id = int_gwno_migrated_claims.claim_id
    left join
    customer_process_complete
    on int_claimcoverage.claim_id = customer_process_complete.anonymous_claim_id

    left join
    int_claim_stp_assessment
    on int_claimcoverage.claim_id = int_claim_stp_assessment.claim_id

    left join
    int_insuranceagreementrole_owner
    on int_claimcoverage.versionedagreement_insuranceagreement_id = int_insuranceagreementrole_owner.insuranceagreement_id
    

)

select * from final
