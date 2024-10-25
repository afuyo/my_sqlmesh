{{
  config(
    materialized = 'table',
    )
}}

with enr_claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('GWDK','GWNO')
    and claim_txmetachange != 'Delete'

), enr_claimgrouping as (
    select
    *
    from {{ ref('enr_claimgrouping') }}
    where claimgrouping_txmetasource in ('GWDK','GWNO')
    and claimgrouping_txmetachange != 'Delete'

), enr_jt_claim_claimgrouping as (
    select
    *
    from {{ ref('enr_jt_claim_claimgrouping') }}

), combine as (
    select
    enr_claimgrouping.claimgrouping_id,
    enr_claimgrouping.claimgrouping_identifier,
    enr_claimgrouping.claimgrouping_name,
    enr_claimgrouping.claimgrouping_typename,
    enr_claim.claim_identifier,
    enr_claim.claim_id,
    enr_claim.claim_txmetasource
    from 
    enr_claimgrouping
    inner join 
    enr_jt_claim_claimgrouping
    on enr_claimgrouping.claimgrouping_id = enr_jt_claim_claimgrouping.jt_claim_claimgrouping_claimgrouping
    inner join 
    enr_claim
    on enr_jt_claim_claimgrouping.jt_claim_claimgrouping_claim = enr_claim.claim_id

), final as (
    select * from combine
)

select * from final
