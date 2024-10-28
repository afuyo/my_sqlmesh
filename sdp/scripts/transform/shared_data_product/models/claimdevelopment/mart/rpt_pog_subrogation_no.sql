{{
  config(
    materialized = 'table',
    )
}}

with int_gwno_subrogation as (
    select
    claimcoverage_id,
    adverseparty_tco_name,
    subrogation_typecode,
    subrogation_name
    from {{ ref('int_gwno_subrogation') }}

), final as (
    select * from int_gwno_subrogation

)

select * from final
