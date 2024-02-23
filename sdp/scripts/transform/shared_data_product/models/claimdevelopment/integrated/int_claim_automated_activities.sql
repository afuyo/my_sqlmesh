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

), count_activities as (
	select 
    claim_number, 
	sum(if(upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) in {{automated_users}}, 1, 0)) number_of_automated_activities,
	sum(1) total_number_of_activities
    from int_claim_activity 
	where activity <> 'Vist'
    group by 1

), final as (
    select * from count_activities
)

select * from final
