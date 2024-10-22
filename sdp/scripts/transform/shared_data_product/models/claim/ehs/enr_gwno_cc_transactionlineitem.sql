{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cc_transactionlineitem') }}
    where retired = 0

), final as (
    select *
    from base
)
    select * from final

