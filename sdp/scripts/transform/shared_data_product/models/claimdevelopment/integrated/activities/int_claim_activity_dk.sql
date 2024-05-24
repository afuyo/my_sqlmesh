{{
  config(
    materialized = 'table',
    )
}}


with union_stream as
(
    select * from {{ref('int_lossadjustmentcaseassessment_stream')}}
    where json_extract_scalar(feature_json, '$.claim_source')  = 'GWDK'
    union all
    select * from {{ref('int_txclaimprovisiontransaction_stream')}}
    where json_extract_scalar(feature_json, '$.claim_source')  = 'GWDK'
    union all
    select * from {{ref('int_claim_stream')}}
    where json_extract_scalar(feature_json, '$.claim_source')  = 'GWDK'
    union all
    select * from {{ref('int_workplanactivity_create_stream')}}
    where json_extract_scalar(feature_json, '$.claim_source')  = 'GWDK'
    union all
    select * from {{ref('int_workplanactivity_close_stream')}}
    where json_extract_scalar(feature_json, '$.claim_source')  = 'GWDK'

), final as (

    select * from union_stream

) select * from final
