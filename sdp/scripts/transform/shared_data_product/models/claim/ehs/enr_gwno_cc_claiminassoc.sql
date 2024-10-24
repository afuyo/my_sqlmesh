{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cc_claiminassoc') }}

), final as (
    select *
    from base
)
    select * from final
