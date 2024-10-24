{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cctl_claimassoctype') }}

), final as (
    select *
    from base
)
    select * from final

