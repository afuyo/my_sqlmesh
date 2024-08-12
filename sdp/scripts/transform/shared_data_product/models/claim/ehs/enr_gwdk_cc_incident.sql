{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwdk_cc_incident') }}

), final as (
    select *
    from base
)
    select * from final
