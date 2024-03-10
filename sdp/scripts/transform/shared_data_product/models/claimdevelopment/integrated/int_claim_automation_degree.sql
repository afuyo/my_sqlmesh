{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER')" %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity') }}    

), int_claim_stp_classification as (
	select
	*
	from {{ ref('int_claim_stp_classification') }}    

), activity_count as (
    /*
    Count the number of automated activities perfomed on a claim as well as the
    the total number of activities.
    These will later be used to derive the degree of automation.
    */
	select 
    claim_number, 
	sum(if(upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) in {{automated_users}}, 1, 0)) number_of_automated_activities,
	sum(1) total_number_of_activities
    from int_claim_activity 
	where activity <> 'Vist'
    group by 1


), claim_stp_dc_automation as (
    /* 
    Add the information about STP reopen and number of activities to the 
    final output, providing a record with complete set of information to
    evaluate STP, DC and automation.
    */
    select 
    int_claim_stp_classification.*,
    activity_count.number_of_automated_activities,
    activity_count.total_number_of_activities,
    cast(activity_count.number_of_automated_activities as decimal(10,2)) / cast(activity_count.total_number_of_activities as decimal(10,2)) as automation_degree
    from 
    int_claim_stp_classification
    left join 
    activity_count
    on int_claim_stp_classification.claim_number = activity_count.claim_number 

), final as (
    select * from claim_stp_dc_automation
)

select * from final
