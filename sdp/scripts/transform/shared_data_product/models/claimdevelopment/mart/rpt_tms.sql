{{
  config(
    materialized = 'table',
    )
}}

with int_tms as (
    select
    * 
    from {{ ref('int_tms') }}
 
), final as (
    select 
    claim_identifier Claim_Number,
    claimstatus_typename Claim_Status,
    date_format(lossdate, '%Y-%m-%d') Claim_Incident_Date,
    date_format(notificationdate, '%Y-%m-%d') Claim_Reported_Date,
    date_format(closedate, '%Y-%m-%d') Claim_Closed_Date,
    date_format(customer_process_complete, '%Y-%m-%d') Customer_Process_Complete_Date,
    lossnotification_method Claim_Source,
    claim_decisionreasondescription,
    loss_cause_typecode Claim_Product_Group,
    --loss_cause_name,
    --loss_type_typecode,
    --loss_type_name,

    productcode Claim_Product_Number,
    productname Claim_Product_Name,

    claim_assigned_user_username Claim_Handler_Login,
    --claim_assigned_user_fullname,
    claim_assigned_group Claim_Office_Name,

    insuranceagreement_identifier Claim_Policy_Number,

    party_partykind Customer_Type,
    maincontact_fullname Customer_Name,
    maincontact_givename Customer_First_Name,
    maincontact_surname Customer_Last_Name,
    maincontact_customernumber Customer_Number,
    email Customer_Email,
    telephone Customer_Mobile_Number,
    --txsocialsecuritynumber_identifier,
    stoptms_ext Claim_Stop_TMS,
    incidentreport Claim_Incident_Only,
    clonedclaim_ext,
    policytype_typecode Claim_Product_Subgroup_Code,
    policytype_name Claim_Product_Subgroup_Name,
    brandid_ext Customer_Company,

    migrated_claimnumber Claim_Legacy_Number,
    migrated_claim_source Claim_Legacy_Type_Name,
    
    stp_indicator Claim_STP,

    current_timestamp Data_Record_Date,
    'Guidewire' as data_claim_system,
    'PROD' as data_environment,
    'TMS NO' as data_source

    from int_tms
    where 
    clonedclaim_ext is null
    and
    party_partykind = 'Person'
    and
    migrated_claim_source <> 'PMS'
    --and
    --incidentreport <> true
    --and
    --stoptms_ext <> true
    
)

select * from final
