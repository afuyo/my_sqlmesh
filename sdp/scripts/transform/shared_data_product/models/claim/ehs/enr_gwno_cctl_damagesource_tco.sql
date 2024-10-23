{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cctl_damagesource_tco') }}

), final as (
    select *
    from base
)
    select * from final
