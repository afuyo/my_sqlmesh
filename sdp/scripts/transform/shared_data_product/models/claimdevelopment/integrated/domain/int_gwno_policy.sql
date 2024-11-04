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

), cctl_policytype as (
    select
    *
    from {{ ref('enr_gwno_cctl_policytype') }}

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
    cc_policy.productnumber_tco,
    cctl_policytype.typecode policytype_typecode, 
    cctl_policytype.l_nb_no policytype_name,
    cc_policy.brandid_ext
    from 
    cc_claim
    inner join
    cc_policy
    on cc_claim.policyid = cc_policy.id
    left join
    cctl_policytype
    on cc_policy.policytype = cctl_policytype.id
  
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
    productnumber_tco,
    policytype_typecode, 
    policytype_name,
    brandid_ext
    from
    combine
)

select * from final
