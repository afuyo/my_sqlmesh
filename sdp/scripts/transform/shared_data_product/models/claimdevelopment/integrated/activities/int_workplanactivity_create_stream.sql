{{
  config(
    materialized = 'table',
    )
}}

with int_workplanactivity_common_stream as (
    select
    *
    from {{ ref('int_workplanactivity_common_stream') }}

), workplanactivity_create_stream as (
    select 
    claim_number,
    anonymous_claim_id,
    activity_id,
    'Create workplan activity' as activity,
    _source_eventtype,
    create_ts as ts,
    revenue_impact,
    activity_occurrence,
    activity_repeated_at,
    feature_json
    from int_workplanactivity_common_stream

), workplanactivity_close_stream as (
    select 
    claim_number,
    anonymous_claim_id,
    activity_id,
    'Close workplan activity' as activity,
    _source_eventtype,
    close_ts as ts,
    revenue_impact,
    activity_occurrence,
    activity_repeated_at,
    feature_json
    from int_workplanactivity_common_stream
    where close_ts is not null

), final as (
    select * from workplanactivity_create_stream
    union all 
    select * from workplanactivity_close_stream
)

select * from final
