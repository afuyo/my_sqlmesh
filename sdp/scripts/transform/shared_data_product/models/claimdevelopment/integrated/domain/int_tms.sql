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
    lossnotification_method lossnotification_method,    
    json_value(feature_json, 'strict $.loss_cause_typecode') as loss_cause_typecode,
    json_value(feature_json, 'strict $.loss_cause_name') as loss_cause_name,
    json_value(feature_json, 'strict $.loss_type_typecode') as loss_type_typecode,
    json_value(feature_json, 'strict $.loss_type_name') as loss_type_name,
    {{ convert_string_to_timestamp('lossoccurrence_datetime') }} as lossdate,
    {{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as notificationdate,
    {{ convert_string_to_timestamp('claim_effectiveperiodend') }} as closedate
    from {{ ref('int_claimcoverage') }}
    where claim_source = 'GWNO'
    and coverage_id is not null

), int_claimrole_maincontact as (
    select
    int_claimrole_maincontact.claim_id,
    int_claimrole_maincontact.party_id,
    int_claimrole_maincontact.partyroleinclaim_typename,
    int_claimrole_maincontact.partyname_fullname,
    int_claimrole_maincontact.partyname_givenname,
    int_claimrole_maincontact.partyname_surname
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

), int_party_socialsecuritynumber_no as (
    select
    party_id,
    txsocialsecuritynumber_identifier
    from {{ ref('int_party_socialsecuritynumber_no') }}

), int_gwno_claim_raw_attributes as (
    select
    claim_id,
    stoptms_ext,
    incidentreport
    from {{ ref('int_gwno_claim_raw_attributes') }}

), int_claim_activity_no as (
    select
    distinct
    anonymous_claim_id,
    claim_number,
    activity
    from {{ ref('int_claim_activity_no') }}
    where activity = 'Gjenåpnet'

), final as (
    select 
    --int_claimcoverage.claim_id,
    int_claimcoverage.claim_identifier,
    --int_claimcoverage.claimstatus_code,
    --int_claimcoverage.claimstatus_name,
    --int_claimcoverage.claimstatus_txtypecode,
    int_claimcoverage.claimstatus_typename,
    int_claimcoverage.lossdate,
    int_claimcoverage.notificationdate,
    int_claimcoverage.closedate,
    int_claimcoverage.lossnotification_method,
    --int_claimcoverage.coverage_id,
    --int_claimrole_maincontact.party_id,
    int_claimcoverage.loss_cause_typecode,
    int_claimcoverage.loss_cause_name,
    int_claimcoverage.loss_type_typecode,
    int_claimcoverage.loss_type_name,
    --int_claimrole_maincontact.partyroleinclaim_typename,
    int_claimrole_maincontact.partyname_fullname,
    int_claimrole_maincontact.partyname_givenname,
    int_claimrole_maincontact.partyname_surname,
    int_party_contactmethods_email.uniformresourcelocator_identifier email,
    int_party_contactmethods_mobile.telephonenumber_identifier telephone,
    int_party_socialsecuritynumber_no.txsocialsecuritynumber_identifier,
    int_gwno_claim_raw_attributes.stoptms_ext,
    int_gwno_claim_raw_attributes.incidentreport
    --int_claim_activity_no.activity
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
    int_party_socialsecuritynumber_no 
    on int_claimrole_maincontact.party_id = int_party_socialsecuritynumber_no.party_id
    left join
    int_gwno_claim_raw_attributes 
    on int_claimcoverage.claim_id = int_gwno_claim_raw_attributes.claim_id
    left join
    int_claim_activity_no
    on int_claimcoverage.claim_id = int_claim_activity_no.anonymous_claim_id
    and int_claim_activity_no.activity is null

)

select * from final
