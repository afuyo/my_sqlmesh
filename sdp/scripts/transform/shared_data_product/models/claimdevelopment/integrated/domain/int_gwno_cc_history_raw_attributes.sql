{{
  config(
    materialized = 'table',
    )
}}

with cc_history as (
    select
    distinct
    id,
    description
    from {{ ref('enr_gwno_cc_history') }}


), final as (
    select 
    'GWNO.ID|GwnoContextHistory:'||cast(id as varchar) activity_id,
    description
    from
    cc_history
)

select * from final
