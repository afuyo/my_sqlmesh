{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = gw_claim_automated_users() %}

with int_claim_activity_with_equivalent_duration as (
    select
    *
    from {{ ref('int_claim_activity_with_equivalent_duration') }}    

), final as (
    select * from int_claim_activity_with_equivalent_duration
)

select * from final
