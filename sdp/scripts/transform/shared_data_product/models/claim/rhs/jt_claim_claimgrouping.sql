{{
  config(
    materialized = 'view',
    )
}}

with jt_claim_claimgrouping as (
    select
    a as claim,
    b as claimgrouping,
    *
    from iceberg.dbo._mn_205630485

), final as (
    select *
    from jt_claim_claimgrouping
)

select * from final
