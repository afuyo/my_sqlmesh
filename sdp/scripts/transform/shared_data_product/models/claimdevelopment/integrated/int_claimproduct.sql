{{
  config(
    materialized = 'table',
    )
}}

with claimcoverage as (
    select distinct
    claim_id,
    claim_identifier,
    claim_source ,
    productspecification_productcode ,
    productspecification_name ,
    productgroupspecification_productcode ,
    productgroupspecification_name 
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO', 'GWDK')
    and productgroupspecification_productcode is not null

), final as (
    select
    *
    from
    claimcoverage
)

select * from final
