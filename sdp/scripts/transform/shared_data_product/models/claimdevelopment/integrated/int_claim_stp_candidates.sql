{{
  config(
    materialized = 'table',
    )
}}

{% set digital_claims_notification_methods = "('Internett', 'Viking', 'DBS', 'Falck', 'External')" %}
{% set health_products_stp_override = "('208', '540', '542', '557')" %}
{% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER')" %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity') }}    

), first_open_all_claims as (
	select 
    claim_number, 
    activity as open_activity, 
    json_extract_scalar(feature_json, '$.lossnotification_method') as lossnotification_method,
	min(ts) as open_ts
    from int_claim_activity 
	where activity = 'Åpnet'
	and json_extract_scalar(feature_json, '$.activity_impact_level') = 'Claim'
	group by 1,2,3

), first_open_digital_claims as (
	select 
    claim_number, 
    open_activity, 
    open_ts 
    from first_open_all_claims 
	where lossnotification_method in {{ digital_claims_notification_methods }}

), first_close_activity_options as (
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
	select * from first_close_activitiy_priority_order where seq = 1

), first_close_activity_health_products as (
	select 
	claim_number health_claim_number, 
	activity health_close_activity, 
	min(ts) as health_close_ts
	from int_claim_activity 
	where activity = 'Kundekorrespondanse' 
	and json_extract_scalar(feature_json, '$.productcode') in {{ health_products_stp_override }}
	and json_extract_scalar(feature_json, '$.claim_stplevel') <> 'Manuell behandling'
	and upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) in {{automated_users}}
	and json_extract_scalar(feature_json, '$.activity_impact_level') = 'Claim'
	group by 1,2

), count_manual_activities_digital_claims as (
    select 
    ca.claim_number,
    first_open_digital_claims.open_ts,
    first_open_digital_claims.open_activity,
    first_close.close_ts,
    first_close.close_activity,
    sum(if(upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) not in {{automated_users}}, 1, 0)) number_of_manual_activities 
    from 
    int_claim_activity ca
    inner join 
    first_open_digital_claims
    on ca.claim_number = first_open_digital_claims.claim_number
    inner join 
    first_close
    on ca.claim_number = first_close.claim_number
    and ca.ts >= first_open_digital_claims.open_ts and ca.ts <= first_close.close_ts
    where ca.activity <> 'Vist'
    group by 1,2,3,4,5
    
), claim_health_products_stp_override as (
	select
	claim_number,
	health_close_activity,
	health_close_ts, -- to be removed
	date_diff('hour', open_ts, health_close_ts) as duration  --to be removed
	from
	first_open_digital_claims 
	inner join
	first_close_activity_health_products 
	on first_open_digital_claims.claim_number = first_close_activity_health_products.health_claim_number
	where date_diff('hour', open_ts, health_close_ts) < 12

), all_claims as (
	select 
	distinct
	ca.claim_number,
	ca.feature_json,
	first_open_all_claims.open_ts
	from 
	first_open_all_claims 
	inner join
	int_claim_activity ca
	on first_open_all_claims.claim_number = ca.claim_number
	and first_open_all_claims.open_ts = ca.ts
	and first_open_all_claims.open_activity = ca.activity
	and json_extract_scalar(ca.feature_json, '$.activity_impact_level') = 'Claim'


), all_claims_dc_stp_tagged as (
	select
	all_claims.claim_number,
	all_claims.open_ts, --to be removed
    --count_manual_activities_digital_claims.open_ts, --to be removed
    count_manual_activities_digital_claims.open_activity, --to be removed
    count_manual_activities_digital_claims.close_ts, --to be removed
    count_manual_activities_digital_claims.close_activity, --to be removed
	count_manual_activities_digital_claims.number_of_manual_activities, --to be removed
	claim_health_products_stp_override.health_close_activity, --to be removed
	claim_health_products_stp_override.health_close_ts, --to be removed
	claim_health_products_stp_override.duration, --to be removed
	1 as claim_count,
	if(first_open_digital_claims.claim_number is not null, 1, 0) as dc_indicator,
	if(claim_health_products_stp_override.claim_number is not null, 1, (if(count_manual_activities_digital_claims.number_of_manual_activities = 0, 1, 0))) as stp_indicator,
	if(claim_health_products_stp_override.claim_number is not null, claim_health_products_stp_override.health_close_activity, (if(count_manual_activities_digital_claims.number_of_manual_activities = 0, count_manual_activities_digital_claims.close_activity, ''))) as stp_reason,
	all_claims.feature_json
	from 
	all_claims
	left join
	first_open_digital_claims
	on all_claims.claim_number = first_open_digital_claims.claim_number
	left join
	count_manual_activities_digital_claims
	on all_claims.claim_number = count_manual_activities_digital_claims.claim_number
	left join
	claim_health_products_stp_override
	on all_claims.claim_number = claim_health_products_stp_override.claim_number

), final as (
    select * from all_claims_dc_stp_tagged
)

select * from final
