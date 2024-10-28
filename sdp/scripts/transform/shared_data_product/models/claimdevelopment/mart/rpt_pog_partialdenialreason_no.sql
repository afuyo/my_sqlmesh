{{
  config(
    materialized = 'table',
    )
}}

with int_gwno_partialdenialreason as (
    select
    claim_id,
    partialdenialreason_typecode, 
    partialdenialreason_name
    from {{ ref('int_gwno_partialdenialreason') }}

), final as (
    select * from int_gwno_partialdenialreason

)

select * from final
