{{
  config(
    materialized = 'view',
    )
}}

with jt_assignedidentifier_party as (
    select
    a as assignedidentifier,
    b as party,
    *
    from iceberg.dbo._mn_170928076

), final as (
    select *
    from jt_assignedidentifier_party
)

select * from final
