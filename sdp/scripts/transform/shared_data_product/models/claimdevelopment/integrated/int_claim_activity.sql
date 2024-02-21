{{
  config(
    materialized = 'table',
    )
}}


with union_stream as
(
    select * from {{ref('int_lossadjustmentcaseassessment_stream')}}
    union all
    select * from {{ref('int_txclaimprovisiontransaction_stream')}}
    union all
    select * from {{ref('int_claim_stream')}}

), final as (

    select * from union_stream

) select * from final
