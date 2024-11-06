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
    'Lukket' as Claim_Status,
    date_format(lossdate, '%Y-%m-%d') Claim_Incident_Date,
    date_format(notificationdate, '%Y-%m-%d') Claim_Reported_Date,
    date_format(first_closedate, '%Y-%m-%d') Claim_Closed_Date,
    lossnotification_method Claim_Source,
    claim_decisionreasondescription,
    loss_cause_name Claim_Product_Group,

    productcode Claim_Product_Number,
    productname Claim_Product_Name,

    claim_assigned_user_username Claim_Handler_Login,
    claim_assigned_group Claim_Office_Name,

    insuranceagreement_identifier Claim_Policy_Number,

    owner_partykind Customer_Type,
    owner_fullname Customer_Name,
    owner_customernumber Customer_Number,
    'Norway' as customer_country,
    --maincontact_fullname,
    email Customer_Email,
    telephone Customer_Mobile_Number,
    policytype_typecode Claim_Product_Subgroup_Code,
    policytype_name Claim_Product_Subgroup_Name,
    case brandid_ext
        when '05' then 'Tryg'
        when '06' then 'Enter'
        else 'Unknown'
        end as Customer_Company,
  
    stp_indicator Claim_STP,

    current_timestamp Data_Record_Date,

    '' as Claim_PC_Branch,
    '' as Customer_Business_Unit,
    '' as Customer_SBU,

    'Guidewire' as data_claim_system,
    'PROD' as data_environment,
    'TMS NO' as data_source

    from int_tms
    where 
    clonedclaim_ext is null
    and
    maincontact_partykind = 'Person'
    and
    migrated_claim_source is null
    and
    lossnotification_method <> 'Falck'
    and
    incidentreport <> true
    and
    stoptms_ext <> true
    and loss_cause_typecode <> 'roadAssistance'
    and productcode <> '328'
    and claim_assigned_group not in ('Spesialskade', 'Spesialskade Bil og Båt', 'Spesialskade Innbo, Bygg og Husdyr', 'Spesialskade Reise', 'Utredning', 'Spesialskade - Uføre Pilot', 'Spesialskade Person og Behandlingsservice')
    and first_closedate > date_add('day',-14,current_timestamp)
   
)

select * from final
