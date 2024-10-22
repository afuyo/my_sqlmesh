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

), cctl_partialdenialreason as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_partialdenialreason') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_claim.claimnumber, 
    cc_claim.claimworkcompid,
    cc_workcomp.partialdenialreason,
    cc_workcomp.id workcompid,
    cctl_partialdenialreason.typecode partialdenialreason_typecode, 
    cctl_partialdenialreason.l_nb_no partialdenialreason_name
    from 
    cc_claim
    inner join
    cc_workcomp
    on cc_claim.claimworkcompid = cc_workcomp.id 
    left join 
    cctl_partialdenialreason
    on cc_workcomp.partialdenialreason = cctl_partialdenialreason.id
    where cc_workcomp.partialdenialreason is not null

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    workcompid,
    partialdenialreason_typecode, 
    partialdenialreason_name
    from
    combine
)

select * from final
