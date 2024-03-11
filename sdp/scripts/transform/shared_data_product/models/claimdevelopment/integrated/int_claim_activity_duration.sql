{{
  config(
    materialized = 'table',
    )
}}

-- Identify which users are automated users (and not an actual claim handler)
{% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER')" %}

with int_claim_activity as (
    select
    *
    from {{ ref('int_claim_activity') }}    

), manual_activity_start_and_end_ts as (
    select
    claim_number,
    activity_id,
    activity,
    _source_eventtype,
    json_extract_scalar(feature_json, '$.notificationdate') as notificationdate,
    lag(ts,1) over (partition by claim_number order by ts, activity_id) as start_ts,
    ts end_ts,
    json_extract_scalar(feature_json, '$.activity_user_memoid') as user,
    json_extract_scalar(feature_json, '$.activity_impact_level') as activity_impact_level,
    json_extract_scalar(feature_json, '$.loss_type_name') as loss_type_name
    from iceberg.sdp.int_claim_activity 
    where upper(json_extract_scalar(feature_json, '$.activity_user_memoid')) not in {{automated_users}}

), manual_activity_duration as (
    select 
    *,
    coalesce(date_diff('second', start_ts, end_ts), 0) activity_duration
    from manual_activity_start_and_end_ts

), final as (
    select * from manual_activity_duration
)

select * from final
