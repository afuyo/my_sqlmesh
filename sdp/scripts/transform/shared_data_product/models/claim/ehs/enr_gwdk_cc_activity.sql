{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwdk_cc_activity') }}
    where retired = 0

), final as (
    select *
    from base
)
    select * from final
