{{
  config(
    materialized = 'table',
    )
}}

with cc_claim as (
    select
    id,
    claimnumber,
    stoptms_ext, 
    incidentreport,
    clonedclaim_ext,
    damagelocation_tco,
    damagesource_tco,
    damagecause_tco
    from {{ ref('enr_gwno_cc_claim') }}


), final as (
    select 
    'GWNO.ClaimID:'||cast(id as varchar) claim_id,
    claimnumber,
    stoptms_ext, 
    incidentreport,
    clonedclaim_ext,
    damagelocation_tco,
    damagesource_tco,
    damagecause_tco
    from
    cc_claim
)

select * from final
