{{
  config(
    materialized = 'table',
    )
}}

with int_workplanactivity_prepare_stream as (
    select
    *
    from {{ ref('int_workplanactivity_prepare_stream') }}

), workplanactivity_create_stream as (
    select 
    activity_id,
    create_ts as ts,
    claim_number,
    'Create workplan activity' as activity,
    anonymous_claim_id,
    _source_eventtype,
    revenue_impact,
    activity_occurrence,
    activity_repeated_at,
    feature_json
    from int_workplanactivity_prepare_stream

), workplanactivity_close_stream as (
    select 
    activity_id,
    close_ts as ts,
    claim_number,
    'Close workplan activity' as activity,
    anonymous_claim_id,
    _source_eventtype,
    revenue_impact,
    activity_occurrence,
    activity_repeated_at,
    feature_json
    from int_workplanactivity_prepare_stream
    where close_ts is not null

), final as (
    select * from workplanactivity_create_stream
    union all 
    select * from workplanactivity_close_stream
)

select * from final
