{{
  config(
    materialized = 'view',
    )
}}

with jt_party_txsocialsecuritynumber as (
    select
    a as party,
    b as txsocialsecuritynumber,
    *
    from iceberg.dbo._mn_55249192

), final as (
    select *
    from jt_party_txsocialsecuritynumber
)

select * from final
