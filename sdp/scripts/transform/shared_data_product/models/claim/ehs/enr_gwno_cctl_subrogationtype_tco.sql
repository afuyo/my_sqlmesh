{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cctl_subrogationtype_tco') }}

), final as (
    select *
    from base
)
    select * from final

