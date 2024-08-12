{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwdk_ccx_tripgenericexpense_tco') }}

), final as (
    select *
    from base
)
    select * from final
