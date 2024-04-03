{{
  config(
    materialized = 'table',
    )
}}


with rtp_claim_activity as (
    select
    cast(activity_id as varchar(255)) activity_id,
    cast(ts as timestamp(3)) ts,
    cast(claim_number as varchar(255)) claim_number,
    cast(activity as varchar(255)) activity,
    cast(anonymous_claim_id as varchar(255)) anonymous_claim_id,
    cast(_source_eventtype as varchar(255)) _source_eventtype,
    cast(revenue_impact as varchar(255)) revenue_impact,
    cast(activity_occurrence as varchar(255)) activity_occurrence,
    cast(activity_repeated_at as timestamp(3)) activity_repeated_at,
    cast(feature_json as varchar(3000)) feature_json
    from {{ ref('rpt_claim_activity') }}

), final as (
    select * from rtp_claim_activity

)

select * from final
