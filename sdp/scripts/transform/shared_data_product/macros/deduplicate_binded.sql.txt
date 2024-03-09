{% macro deduplicate_binded(table_,source_='dbo',filter_=' 1=1' ) %}


with base as (

    select *
    from {{ source(source_, table_) }} dedup_sub
    where
        {{filter_}}
    and
        dedup_sub.kafka_offset =
        (

            select max(kafka_offset) as kafka_offset
            from {{ source(source_, table_) }} dedup_at --at point in time snapshot
            where
                dedup_at.kafka_key = dedup_sub.kafka_key
            and
                {{filter_}}

            {% if is_incremental() %}
                and  kafka_offset > (select max(kafka_offset) from {{ this }} where kafka_partition = dedup_at.kafka_partition)
            {% endif %}

            group by dedup_at.kafka_key
        )

    {% if is_incremental() %}
      and  kafka_offset > (select max(kafka_offset) from {{ this }} where kafka_partition = dedup_sub.kafka_partition)
    {% endif %}

)
select
     *,
    '{{invocation_id}}' as invocation_id,
    cast(current_timestamp as timestamp(6)) as invocation_dts
from base
{% endmacro %}