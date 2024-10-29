{{
  config(
    materialized = 'table',
    )
}}

-- Identify which notification methods qualify a claim as digital reported (= digital claim)
{% set digital_claims_notification_methods = gw_digital_claims_notification_methods() %}

-- STP calculations for some health products deviates from the ordinary approach. These are the product codes:
{% set health_products_stp_override = gw_health_products_stp_override() %}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity_no') }}

), identify_csr_reported_claim as (
	select
	distinct
	claim_number,
	anonymous_claim_id as claim_id,
	1 as reported_in_csr_portal 
	from int_claim_activity
	where 
	_source_eventtype = 'History' and
	json_extract_scalar(feature_json, '$.activity_description') like 'New claim saved by ______ via the FNOL Portal'

), claim_creation_info as (
	-- Identify the create time for all claims, given by the activity 'Skadeopprettelse',
	-- and check if claim has been digitally reported.
	select 
    int_claim_activity.claim_number, 
	int_claim_activity.anonymous_claim_id as claim_id,
    int_claim_activity.activity as create_activity, 
	int_claim_activity.feature_json,
	json_extract_scalar(int_claim_activity.feature_json, '$.notificationdate') as notificationdate,
	-- If the claim was digitally reported and CSRuser is not involved, set dc_indicator = 1:
	if(json_extract_scalar(int_claim_activity.feature_json, '$.lossnotification_method') in {{ digital_claims_notification_methods }} and (json_extract_scalar(int_claim_activity.feature_json, '$.claim_csruser_username') = '' or identify_csr_reported_claim.reported_in_csr_portal is null), 1, 0) as dc_indicator, 
	int_claim_activity.ts as create_ts
    from 
	int_claim_activity 
	left join
	identify_csr_reported_claim
	on int_claim_activity.anonymous_claim_id = identify_csr_reported_claim.claim_id
	where int_claim_activity.activity = 'Skadeopprettelse'

), first_close_activity_options as (
	/* 
	Find the activity that is considered to be the time when the customer perceives the claim to be closed, which is either:
 		- Konklusjonsbrev (conclusion letter sent)
 		- Avslagsbrev (rejection letter sent)
 		- Lukket (claim is closed)
 		- Betaling (final payment done)
   	This will be the trigger/end point for doing the STP assessment and also used as the STP reason in the end.
	*/
	select 
	claim_number, 
	activity as close_activity, 
	min(ts) as close_ts
	from int_claim_activity 
	where (
			(activity in ('Konklusjonsbrev', 'Avslagsbrev', 'Lukket') and json_extract_scalar(feature_json, '$.activity_impact_level') = 'Claim')
			or 
			(activity = 'Betaling')
			or
			(activity = 'Kundekorrespondanse' 
				and json_extract_scalar(feature_json, '$.line_of_business') in ('Personbil','Næringsbil')
				and json_extract_scalar(feature_json, '$.loss_cause_name') in ('Eneuhell', 'Dyr')
				and json_extract_scalar(feature_json, '$.claim_hist_stplevel') = 'Awaiting Assessment (DBS)'
			)
		  )
	group by 1,2

), first_close_activitiy_priority_order as (
	-- If there are multiple potential trigger STP activities performed, they are sorted 
	-- ascending based on their timestamps.
	select 
	claim_number,
	close_activity,
	close_ts,
	rank() over (partition by claim_number order by close_ts, close_activity) as seq
	from first_close_activity_options

), first_close_activity as (
	-- Pick the STP trigger activity available with highest priority
	select
	claim_number,
	close_activity,
	close_ts
	from first_close_activitiy_priority_order 
	where seq = 1

), claim_activity_count_between_triggerevents as (
	/* 
	To be considered an STP claim there must be no manual activites performed between the
   	create time and the STP trigger point/close time (from first_close_activity).
   	Counting the number of manual activities in between disregarding any view-activities ('Vist').
	*/
    select 
    ca.claim_number,
    claim_creation_info.create_ts,
    claim_creation_info.create_activity,
    first_close_activity.close_ts,
    first_close_activity.close_activity,
    sum(if(upper(json_extract_scalar(ca.feature_json, '$.activity_performer_username')) not in {{automated_users}}, 1, 0)) number_of_manual_activities_in_stp_window 
    from 
    int_claim_activity ca
    inner join 
    claim_creation_info
    on ca.claim_number = claim_creation_info.claim_number
    inner join 
    first_close_activity
    on ca.claim_number = first_close_activity.claim_number
    and ca.ts >= claim_creation_info.create_ts and ca.ts <= first_close_activity.close_ts
    where ca.activity <> 'Vist'
    group by 1,2,3,4,5

), manual_claim_activity_count_occuring as (
	/* 
	Even though the final/closing STP trigger event has not occured it is possible to classify a claim
	as non-STP by the occurrence of manual activity
	*/
    select 
    ca.claim_number,
    claim_creation_info.create_ts,
    claim_creation_info.create_activity,
    sum(if(upper(json_extract_scalar(ca.feature_json, '$.activity_performer_username')) not in {{automated_users}}, 1, 0)) number_of_manual_activities 
    from 
    int_claim_activity ca
    inner join 
    claim_creation_info
    on ca.claim_number = claim_creation_info.claim_number
    and ca.ts >= claim_creation_info.create_ts
    where ca.activity <> 'Vist'
    group by 1,2,3


), first_close_activity_health_products as (
	/* 
	A few selected health products have an additional set of rules to identify the STP trigger point/close activity,
  	looking for the first occurrence of the activity 'Kundekorrespondanse' with some additional criteria.
   	If this occurs it will precede the ordinary/general set of rules and the STP reason will be set to 'Kundekorrespondanse'.
	*/
	select 
	claim_number health_claim_number, 
	activity health_close_activity, 
	min(ts) as health_close_ts
	from int_claim_activity 
	where activity = 'Kundekorrespondanse' 
	and json_extract_scalar(feature_json, '$.productcode') in {{ health_products_stp_override }}
	and upper(json_extract_scalar(feature_json, '$.line_of_business')) like {{ gw_health_lob_stp_override() }} 
	and json_extract_scalar(feature_json, '$.claim_hist_stplevel') <> 'Manuell behandling'
	and upper(json_extract_scalar(feature_json, '$.activity_performer_username')) in {{automated_users}}
	and json_extract_scalar(feature_json, '$.activity_impact_level') = 'Claim'
	group by 1,2

), claim_health_products_stp_override as (
	-- For the health products STP override to come into play, the time between the claim create time
	-- and the 'Kundekorrespondanse' activity must be less than a specified number of hours.
	select
	claim_number,
	health_close_activity,
	health_close_ts
	from
	claim_creation_info
	inner join
	first_close_activity_health_products 
	on claim_creation_info.claim_number = first_close_activity_health_products.health_claim_number
	where date_diff('hour', create_ts, health_close_ts) < {{ gw_health_products_create_close_limit() }}

), collect_stp_decision_base as (
	select
	claim_creation_info.claim_number,
	claim_creation_info.claim_id,
	claim_creation_info.dc_indicator,
	claim_creation_info.create_ts,
	claim_creation_info.create_activity,
	first_close_activity.close_ts,
	first_close_activity.close_activity,
	claim_activity_count_between_triggerevents.number_of_manual_activities_in_stp_window,
	manual_claim_activity_count_occuring.number_of_manual_activities,
	claim_health_products_stp_override.health_close_ts,
	claim_health_products_stp_override.health_close_activity,
	claim_creation_info.feature_json,
	{{ convert_string_to_timestamp('notificationdate') }} as notificationdate,
	1 as claim_count,
	if(first_close_activity.close_activity is null, 0, 1) as stp_normal_close_detected,
	if(claim_health_products_stp_override.health_close_activity is null, 0, 1) as stp_health_product_override,
	if(claim_health_products_stp_override.health_close_activity is null, 0, 1) as stp_health_product_close_detected,
	if(claim_creation_info.dc_indicator = 1, if(claim_health_products_stp_override.health_close_activity is not null, claim_health_products_stp_override.health_close_ts, first_close_activity.close_ts), claim_creation_info.create_ts) as stp_close_ts,
	if(claim_health_products_stp_override.health_close_activity is not null, claim_health_products_stp_override.health_close_activity, first_close_activity.close_activity) as stp_close_activity
	from 
	claim_creation_info
	left join
	first_close_activity
	on claim_creation_info.claim_number = first_close_activity.claim_number
	left join
	claim_activity_count_between_triggerevents
	on claim_creation_info.claim_number = claim_activity_count_between_triggerevents.claim_number
	left join
	manual_claim_activity_count_occuring
	on claim_creation_info.claim_number = manual_claim_activity_count_occuring.claim_number
	left join
	claim_health_products_stp_override
	on claim_creation_info.claim_number = claim_health_products_stp_override.claim_number

), stp_decision as (
    select
	*,
	-- Set stp_indicator = 0 if confirmed not an STP, set_indicator = 1 if confirmed STP and stp_indicator = -1 if no conclusion yet (no close activity detected yet)
	if(dc_indicator = 0, 0, 
		if((health_close_activity is not null) or (close_activity is not null and number_of_manual_activities_in_stp_window = 0) , 1, 
			if((close_activity is not null and number_of_manual_activities_in_stp_window <> 0) or (close_activity is null and number_of_manual_activities <> 0), 0, -1))) 
				as stp_indicator,
	if(dc_indicator = 0, 'Ikke meldt digitalt', if(close_activity is null and number_of_manual_activities <> 0, 'Manuell aktivitet detektert', stp_close_activity)) as stp_reason
	from collect_stp_decision_base

), stp_reopen_activity as (
    /*
     Look for occurrences where an STP claim later has been reopened
     by checking for the activity 'Gjenåpnet' where its timestamp is greater
     than the STP close/trigger activity.
     Only consider activities on the Claim level.
    */
	select 
	stp_decision.claim_number,
	min(int_claim_activity.ts) as reopen_ts
	from 
	stp_decision
	inner join
	int_claim_activity
	on stp_decision.claim_number = int_claim_activity.claim_number 
	and stp_decision.stp_indicator = 1
	and int_claim_activity.ts > stp_decision.stp_close_ts 
	and int_claim_activity.activity = 'Gjenåpnet'
	and json_extract_scalar(int_claim_activity.feature_json, '$.activity_impact_level') = 'Claim'
	group by 1

), stp_reopen_indicator as (
    select
	stp_decision.*,
	stp_reopen_activity.reopen_ts,
	if(stp_reopen_activity.reopen_ts is not null, 1, 0) as stp_reopen
	from 
	stp_decision
	left join
	stp_reopen_activity
	on stp_decision.claim_number = stp_reopen_activity.claim_number

), final as (
    select
	*
	from stp_reopen_indicator
)

select * from final
