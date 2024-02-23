{{
  config(
    materialized = 'table',
    )
}}


with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity') }}    

), int_claim_stp_dc_classification as (
	select
	*
	from {{ ref('int_claim_stp_dc_classification') }}    

), stp_reopen_activity as (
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

), final as (
    select * from stp_reopen_activity
)

select * from final
