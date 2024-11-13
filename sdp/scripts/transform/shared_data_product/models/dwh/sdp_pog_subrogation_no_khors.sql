{{
  config(
    materialized = 'table',
    )
}}

with rpt_pog_subrogation_no as (
    select
    cast(claimcoverage_id as varchar(255)) claimcoverage_id,
    cast(adverseparty_tco_name as varchar(255)) adverseparty_tco_name,
    cast(subrogation_typecode as varchar(255)) subrogation_typecode,
    cast(subrogation_name as varchar(255)) subrogation_name
    from {{ ref('rpt_pog_subrogation_no') }}

), final as (
    select * from rpt_pog_subrogation_no

)

select * from final
