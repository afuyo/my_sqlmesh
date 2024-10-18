{{
  config(
    materialized = 'view',
    )
}}

with base as (
    select
    *
    from {{ ref('stg_gwno_cctl_compensabilitydecision') }}

), final as (
    select *
    from base
)
    select * from final

