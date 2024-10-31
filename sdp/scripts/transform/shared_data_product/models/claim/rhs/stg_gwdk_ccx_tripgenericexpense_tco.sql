{{
  config(
    materialized = 'table',
    )
}}

with base as (
    select
    *
    from {{gw_raw_database_and_schema()}}.ui_guidewire_cda_topics_ncs_gwdk_cc_ccx_tripgenericexpense_tco dedup_sub
    where
          1=1
    and
        dedup_sub.kafka_offset =
        (
            select max(kafka_offset) as kafka_offset
            from {{gw_raw_database_and_schema()}}.ui_guidewire_cda_topics_ncs_gwdk_cc_ccx_tripgenericexpense_tco dedup_at --at point in time snapshot
            where
                dedup_at.id = dedup_sub.id
            and
                dedup_at.kafka_partition = dedup_sub.kafka_partition
            and
                  1=1

            group by
            dedup_at.id, dedup_at.kafka_partition
        )

), dedup as (
    select
    *,
    cast(from_unixtime(updatetime/1000000) as timestamp(6)) as meta_load_dts
    from base

), final as (
    select *
    from dedup
)
    select * from final
