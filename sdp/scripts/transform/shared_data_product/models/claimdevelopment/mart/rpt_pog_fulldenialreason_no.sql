{{
  config(
    materialized = 'table',
    )
}}

with int_gwno_fulldenialreason as (
    select
    claim_id,
    fulldenialreason_typecode, 
    fulldenialreason_name
    from {{ ref('int_gwno_fulldenialreason') }}

), final as (
    select * from int_gwno_fulldenialreason

)

select * from final
