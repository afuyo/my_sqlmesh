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

), cc_fulldenialreason as (
    select
    *
    from {{ ref('enr_gwno_cc_fulldenialreason') }}

), cctl_fulldenialreason as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_fulldenialreason') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_claim.claimnumber, 
    cc_workcomp.id workcompid,
    cc_workcomp.partialdenialreason,
    cc_fulldenialreason.id fulldenialreasonid,
    cctl_fulldenialreason.typecode fulldenialreason_typecode, 
    cctl_fulldenialreason.l_nb_no fulldenialreason_name
    from 
    cc_claim
    inner join
    cc_workcomp
    on cc_claim.claimworkcompid = cc_workcomp.id 
    left join
    cc_fulldenialreason
    on cc_workcomp.id = cc_fulldenialreason.claimworkercompid 
    left join 
    cctl_fulldenialreason
    on cc_fulldenialreason.fulldenialreasoncode = cctl_fulldenialreason.id
    where cc_fulldenialreason.fulldenialreasoncode is not null

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    workcompid,
    fulldenialreasonid,
    fulldenialreason_typecode, 
    fulldenialreason_name
    from
    combine
)

select * from final
