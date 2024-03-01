{{
  config(
    materialized = 'table',
    )
}}

-- Identify which notification methods qualify a claim as digital reported (= digital claim)
{% set digital_claims_notification_methods = "('Internett', 'Viking', 'DBS', 'Falck', 'External')" %}

-- STP calculations for some health products deviates from the ordinary approach. These are the product codes:
{% set health_products_stp_override = "('208', '540', '542', '557')" %}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER')" %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity') }}    

), createtime_all_claims as (
	-- Identify the create time for all claims, given by the activity 'Skadeopprettelse'
	select 
    claim_number, 
    activity as create_activity, 
    json_extract_scalar(feature_json, '$.lossnotification_method') as lossnotification_method,
	ts as create_ts
    from int_claim_activity 
	where activity = 'Skadeopprettelse'

), createtime_digital_claims as (
	-- Identify the subset of claims considered to be digital claims based on the notification method
	select 
    claim_number, 
    create_activity, 
    create_ts 
    from createtime_all_claims 
	where lossnotification_method in {{ digital_claims_notification_methods }}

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
			(activity in ('Konklusjonsbrev', 'Avslagsbrev', 'Lukket') or (activity = 'Betaling' and json_extract_scalar(feature_json, '$.paymenttypecode') = 'final'))
		  )
	and json_extract_scalar(feature_json, '$.activity_impact_level') = 'Claim'
	group by 1,2

), first_close_activitiy_priority_order as (
	/* 
	If there are multiple potential trigger STP activities performed, they are sorted in prioritized order.
		1 - Avslagsbrev
		2 - Konklusjonsbrev
		3 - Betaling
		4 - Lukket
	*/
	select 
	rank() over (partition by claim_number order by 
		case close_activity
			when 'Avslagsbrev' then 1
			when 'Konklusjonsbrev' then 2
			when 'Betaling' then 3
			when 'Lukket' then 4
			else 9
		end) as seq,
	* 
	from first_close_activity_options

), first_close as (
	-- Pick the STP trigger activity available with highest priority
	select * from first_close_activitiy_priority_order where seq = 1

), count_manual_activities_digital_claims as (
	/* 
	To be considered an STP claim there must be no manual activites performed between the
   	create time and the STP trigger point/close time. 
   	Counting the number of manual activities in between.
	*/
    select 
    ca.claim_number,
    createtime_digital_claims.create_ts,
    createtime_digital_claims.create_activity,
    first_close.close_ts,
    first_close.close_activity,
    sum(if(upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) not in {{automated_users}}, 1, 0)) number_of_manual_activities 
    from 
    int_claim_activity ca
    inner join 
    createtime_digital_claims
    on ca.claim_number = createtime_digital_claims.claim_number
    inner join 
    first_close
    on ca.claim_number = first_close.claim_number
    and ca.ts >= createtime_digital_claims.create_ts and ca.ts <= first_close.close_ts
    where ca.activity <> 'Vist'
    group by 1,2,3,4,5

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
	and upper(json_extract_scalar(feature_json, '$.line_of_business')) like '%HEALTH%'
	and json_extract_scalar(feature_json, '$.claim_stplevel') <> 'Manuell behandling'
	and upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) in {{automated_users}}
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
	createtime_digital_claims 
	inner join
	first_close_activity_health_products 
	on createtime_digital_claims.claim_number = first_close_activity_health_products.health_claim_number
	where date_diff('hour', create_ts, health_close_ts) < 12

), all_claims as (
	select 
	ca.claim_number,
	ca.feature_json,
	createtime_all_claims.create_ts,
	json_extract_scalar(feature_json, '$.notificationdate') as notificationdate
	from 
	createtime_all_claims 
	inner join
	int_claim_activity ca
	on createtime_all_claims.claim_number = ca.claim_number
	and createtime_all_claims.create_ts = ca.ts
	and createtime_all_claims.create_activity = ca.activity

), all_claims_dc_stp_tagged as (
	select
	all_claims.claim_number,
	if(claim_health_products_stp_override.claim_number is not null, claim_health_products_stp_override.health_close_ts, first_close.close_ts) as stp_close_ts,
	{{ convert_string_to_timestamp('notificationdate') }} as notificationdate,
	1 as claim_count,
	if(createtime_digital_claims.claim_number is not null, 1, 0) as dc_indicator,
	if(claim_health_products_stp_override.claim_number is not null, 1, (if(count_manual_activities_digital_claims.number_of_manual_activities = 0, 1, 0))) as stp_indicator,
	if(claim_health_products_stp_override.claim_number is not null, claim_health_products_stp_override.health_close_activity, (if(count_manual_activities_digital_claims.number_of_manual_activities = 0, count_manual_activities_digital_claims.close_activity, ''))) as stp_reason,
	all_claims.feature_json
	from 
	all_claims
	left join
	createtime_digital_claims
	on all_claims.claim_number = createtime_digital_claims.claim_number
	left join
	count_manual_activities_digital_claims
	on all_claims.claim_number = count_manual_activities_digital_claims.claim_number
	left join
	claim_health_products_stp_override
	on all_claims.claim_number = claim_health_products_stp_override.claim_number
	left join
	first_close
	on
	all_claims.claim_number = first_close.claim_number 

), final as (
    select * from all_claims_dc_stp_tagged
)

select * from final
