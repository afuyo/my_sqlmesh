{{
  config(
    materialized = 'table',
    )
}}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity_no') }}

), final as (
    select * from int_claim_activity

)

select * from final
