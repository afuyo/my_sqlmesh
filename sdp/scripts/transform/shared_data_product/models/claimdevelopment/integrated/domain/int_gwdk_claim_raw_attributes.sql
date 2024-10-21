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
    falckclaimnumber_tco
    from {{ ref('enr_gwdk_cc_claim') }}


), final as (
    select 
    'GWDK.ClaimID:'||cast(id as varchar) claim_id,
    claimnumber,
    stoptms_ext, 
    incidentreport,
    falckclaimnumber_tco
    from
    cc_claim
)

select * from final
