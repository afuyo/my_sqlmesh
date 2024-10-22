{{
  config(
    materialized = 'table',
    )
}}

with cc_claim as (
    select
    *
    from {{ ref('enr_gwno_cc_claim') }}

), cc_workcomp as (
    select
    *
    from {{ ref('enr_gwno_cc_workcomp') }}

), cctl_compensabilitydecision as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_compensabilitydecision') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_claim.claimnumber, 
    cc_workcomp.id workcompid,
    cctl_compensabilitydecision.typecode compensabilitydecision_typecode, 
    cctl_compensabilitydecision.l_nb_no compensabilitydecision_name
    from 
    cc_claim
    inner join
    cc_workcomp
    on cc_claim.claimworkcompid = cc_workcomp.id 
    left join 
    cctl_compensabilitydecision
    on cc_workcomp.compensable = cctl_compensabilitydecision.id
    where cc_workcomp.compensable is not null

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    workcompid,
    compensabilitydecision_typecode, 
    compensabilitydecision_name
    from
    combine
)

select * from final
