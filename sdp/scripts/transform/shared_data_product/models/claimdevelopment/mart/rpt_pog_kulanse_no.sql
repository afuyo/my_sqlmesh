{{
  config(
    materialized = 'table',
    )
}}

with int_gwno_kulanse as (
    select
    claimcoverage_id,
    kulanse,
    transactionamount
    from {{ ref('int_gwno_kulanse') }}

), final as (
    select * from int_gwno_kulanse

)

select * from final
