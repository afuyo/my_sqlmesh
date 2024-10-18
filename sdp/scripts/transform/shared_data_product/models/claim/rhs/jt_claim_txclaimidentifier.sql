{{
  config(
    materialized = 'view',
    )
}}

with jt_claim_txclaimidentifier as (
    select
    a as claim,
    b as txclaimidentifier,
    *
    from iceberg.dbo._mn_34615714

), final as (
    select *
    from jt_claim_txclaimidentifier
)

select * from final
