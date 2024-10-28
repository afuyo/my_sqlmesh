{{
  config(
    materialized = 'table',
    )
}}

with rpt_pog_partialdenialreason_no as (
    select
    cast(claim_id as varchar(255)) claim_id,
    cast(partialdenialreason_typecode as varchar(255)) partialdenialreason_typecode,
    cast(partialdenialreason_name as varchar(255)) partialdenialreason_name
    from {{ ref('rpt_pog_partialdenialreason_no') }}

), final as (
    select * from rpt_pog_partialdenialreason_no

)

select * from final
