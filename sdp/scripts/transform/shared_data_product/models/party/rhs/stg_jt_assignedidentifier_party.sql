{{
  config(
    materialized = 'table',
    )
}}

with base as (

    select *
    from {{ source('dbo', 'jt_assignedidentifier_party') }} dedup_sub
    where
          1=1
    and
        dedup_sub.kafka_offset =
        (
            select max(kafka_offset) as kafka_offset
            from {{ source('dbo', 'jt_assignedidentifier_party') }} dedup_at --at point in time snapshot
            where
                dedup_at.assignedidentifier = dedup_sub.assignedidentifier
            and
                dedup_at.party = dedup_sub.party
            and
                dedup_at.kafka_partition = dedup_sub.kafka_partition
            and
                  1=1
            group by dedup_at.assignedidentifier, dedup_at.party, dedup_at.kafka_partition
        )

)
select
     *,
    'da96a836-97f2-4ea7-a796-235e615fac07' as invocation_id,
    cast(current_timestamp as timestamp(6)) as invocation_dts,
     cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts
from base
