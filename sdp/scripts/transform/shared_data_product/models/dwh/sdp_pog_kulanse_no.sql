{{
  config(
    materialized = 'table',
    )
}}

with rpt_pog_kulanse_no as (
    select
    cast(claimcoverage_id as varchar(255)) claimcoverage_id,
    cast(kulanse as varchar(255)) kulanse,
    transactionamount
    from {{ ref('rpt_pog_kulanse_no') }}

), final as (
    select * from rpt_pog_kulanse_no

)

select * from final
