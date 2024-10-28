{{
  config(
    materialized = 'table',
    )
}}

with rpt_pog_fulldenialreason_no as (
    select
    cast(claim_id as varchar(255)) claim_id,
    cast(fulldenialreason_typecode as varchar(255)) fulldenialreason_typecode,
    cast(fulldenialreason_name as varchar(255)) fulldenialreason_name
    from {{ ref('rpt_pog_fulldenialreason_no') }}

), final as (
    select * from rpt_pog_fulldenialreason_no

)

select * from final
