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

), final as (

    select * from union_stream

) select * from final


/*
with union_bundled_items as
(
    {{dbt_utils.union_relations(
        relations=[
            ref('int_lossadjustmentcaseassessment_stream'),
            ref('int_txclaimprovisiontransaction_stream')
        ],
        exclude=[
            "_dbt_source_relation"
        ]
    )}}

), final as (

    select * from union_bundled_items

) select * from final

*/