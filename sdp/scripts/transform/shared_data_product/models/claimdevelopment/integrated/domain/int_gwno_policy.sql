{{
  config(
    materialized = 'table',
    )
}}

with cc_claim as (
    select
    *
    from {{ ref('enr_gwno_cc_claim') }}

), cc_policy as (
    select
    *
    from {{ ref('enr_gwno_cc_policy') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_policy.id policyid,
    cc_policy.objektnr_tco,
    cc_policy.productsequencenumber_tno,
    cc_policy.policynumber,
    cc_policy.stednr_tco,
    cc_policy.modulenr_tno,
    cc_policy.customertype_tco,
    cc_policy.productnumber_tco
    from 
    cc_claim
    inner join
    cc_policy
    on cc_claim.policyid = cc_policy.id
  
), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    policyid,
    objektnr_tco,
    productsequencenumber_tno,
    policynumber,
    stednr_tco,
    modulenr_tno,
    customertype_tco,
    productnumber_tco
    from
    combine
)

select * from final
