{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwdk_cctl_tripgenexptype_tco') }}

), final as (
    select *
    from base
)
    select * from final
