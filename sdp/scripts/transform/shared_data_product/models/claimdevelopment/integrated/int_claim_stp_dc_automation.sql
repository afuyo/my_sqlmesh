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

), int_claim_stp_dc_classification as (
	select
	*
	from {{ ref('int_claim_stp_dc_classification') }}    

), stp_reopen_activity as (
    /*
     Look for occurrences where an STP claim later has been reopened
     by checking for the activity 'Gjenåpnet' where its timestamp is greater
     than the STP close/trigger activity.
     Only consider activities on the Claim level.
    */
	select 
	stp.claim_number,
	min(ca.ts) as reopen_ts
	from 
	int_claim_stp_dc_classification stp
	inner join
	int_claim_activity ca
	on stp.claim_number = ca.claim_number 
	and stp.stp_indicator = 1
	and ca.ts > stp.stp_close_ts 
	and ca.activity = 'Gjenåpnet'
	and json_extract_scalar(ca.feature_json, '$.activity_impact_level') = 'Claim'
	group by 1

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
    int_claim_stp_dc_classification.*,
    if(stp_reopen_activity.claim_number is not null, 1, 0) as stp_reopen,
    stp_reopen_activity.reopen_ts as stp_reopen_ts,
    activity_count.number_of_automated_activities,
    activity_count.total_number_of_activities
    from 
    int_claim_stp_dc_classification
    left join
    stp_reopen_activity
    on int_claim_stp_dc_classification.claim_number = stp_reopen_activity.claim_number
    left join 
    activity_count
    on int_claim_stp_dc_classification.claim_number = activity_count.claim_number 

), final as (
    select * from claim_stp_dc_automation
)

select * from final
