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
    incidentreport
    from {{ ref('enr_gwno_cc_claim') }}


), final as (
    select 
    'GWNO.ClaimID:'||cast(id as varchar) claim_id,
    claimnumber,
    stoptms_ext, 
    incidentreport
    from
    cc_claim
)

select * from final
