{{
  config(
    materialized = 'table',
    )
}}

with enr_claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('GWNO', 'GWDK')
    and claim_txmetachange <> 'Delete'

), enr_txclaimidentifier as (
    select
    *
    from {{ ref('enr_txclaimidentifier') }}
    where txclaimidentifier_txmetasource in ('PMS','GWDK','GWNO')
    and txclaimidentifier_txmetachange <> 'Delete'

), enr_jt_claim_txidentifier as (
    select
    *
    from {{ ref('enr_jt_claim_txclaimidentifier') }}

), combine as (
    select 
    enr_claim.claim_id,
    enr_claim.claim_identifier,
    enr_claim.claim_txmetasource,
    enr_txclaimidentifier.txclaimidentifier_id,
    enr_txclaimidentifier.txclaimidentifier_identifier,
    enr_txclaimidentifier.txclaimidentifier_txmetasource
    from 
    enr_claim
    inner join
    enr_jt_claim_txclaimidentifier
    on enr_claim.claim_id = enr_jt_claim_txclaimidentifier.jt_claim_txclaimidentifier_claim
    inner join
    enr_txclaimidentifier
    on enr_jt_claim_txclaimidentifier.jt_claim_txclaimidentifier_txclaimidentifier = enr_txclaimidentifier.txclaimidentifier_id


), final as (
    select 
    *
    from
    combine
)

select * from final
