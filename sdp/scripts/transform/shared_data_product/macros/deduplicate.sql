{#- All three dedu methods we've been using so far -#}

{#- completely removing window functions, seems to be the most efficient one -#}

{% macro deduplicate_binded(table_,column_,source_='dbo',filter_=' 1=1' ) %}

{#- DEPRECATED  -#}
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
                dedup_at.{{column_}} = dedup_sub.{{column_}}
            and
                dedup_at.kafka_partition = dedup_sub.kafka_partition
            and
                {{filter_}}

            {% if is_incremental() %}
                and  kafka_offset > (select max(kafka_offset) from {{ this }} where id = dedup_at.id)
            {% endif %}

            group by dedup_at.{{column_}}, dedup_at.kafka_partition
        )

    {% if is_incremental() %}
      and  kafka_offset >= (select max(kafka_offset) from {{ this }} where id = dedup_sub.id)
    {% endif %}

)
select
     *,
    '{{invocation_id}}' as invocation_id,
    cast(current_timestamp as timestamp(6)) as invocation_dts,
     cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts
from base
{% endmacro %}

{#- getting rid off window functions all together, because Trino may have problems with spilll to disk when windows become to large -#}

{% macro deduplicate_binded1(table_,column_,source_='dbo',filter_=' 1=1' ) %}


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
            {% for column in column_ %}

                dedup_at.{{column}} = dedup_sub.{{column}}
                 {%- if not loop.last %}
                     and
                 {% endif -%}

            {% endfor %}

            and
                dedup_at.kafka_partition = dedup_sub.kafka_partition
            and
                {{filter_}}

            {% if is_incremental() %}
                and  kafka_offset > (select coalesce(max(kafka_offset),0) from {{ this }}  
                where 
                {% for column in column_ %}

                    {{column}} = dedup_at.{{column}}
                    {%- if not loop.last %}
                         and
                     {% endif -%}

                {% endfor %}
                )
            {% endif %}

            group by
             {% for column in column_ %}

                dedup_at.{{column}}
                 {%- if not loop.last %},
                 {% endif -%}

            {% endfor %}
            , dedup_at.kafka_partition
        )

    {% if is_incremental() %}
      and  kafka_offset > (select coalesce(max(kafka_offset),0) from {{ this }}
       where 

       {% for column in column_ %}

            {{column}} = dedup_sub.{{column}}
                 {%- if not loop.last %}
                    and
                 {% endif -%}

        {% endfor %}
       
       )
    {% endif %}

)
select
     *,
    '{{invocation_id}}' as invocation_id,
    cast(current_timestamp as timestamp(6)) as invocation_dts,
     cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts
from base
{% endmacro %}

{#- variant using explicit join -#}
{%- macro deduplicate_binded2(table_,column_,source_='dbo',filter_=' 1=1' ) -%}

with point_in_time as (
    select
        max(kafka_offset) as kafka_offset,
        kafka_partition,
        dedup_at.{{column_}}
    from
        {{ source(source_, table_) }} dedup_at --at point in time snapshot
    where
        {{ filter_ }}

    {% if is_incremental() %}
      and  dedup_at.kafka_offset > (select max(kafka_offset) from {{ this }} where kafka_partition = dedup_at.kafka_partition)
    {% endif %}

    group by 2,3
),
base as (
    select dedup_sub.*
    from (
        select *
        from
            {{ source(source_, table_) }}
        where
            {{filter_}}
        ) dedup_sub
    inner join point_in_time
    on dedup_sub.kafka_partition = point_in_time.kafka_partition and dedup_sub.{{column_}} = point_in_time.{{column_}} and dedup_sub.kafka_offset = point_in_time.kafka_offset



)
select
     *,
    '{{invocation_id}}' as invocation_id,
    cast(current_timestamp as timestamp(6)) as invocation_dts,
     cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts
from base
{% endmacro %}

{#- using combination of group by and window functions, because Trino may have problems with spilll to disk when windows become to large -#}

{% macro deduplicate_group_by(
    source_,
    table_,
    use_window_,
    columns_,
    predicate_="1=1",
    unique_key_="id"
    ) %}
  {% set num_of_columns = columns_ | length %}
  {{ log('num_of_columns: ' ~ num_of_columns, info=True) }}
  with base as (
    select
    {% for column in columns_ %}
        {{ column }},
    {% endfor %}
        max(kafka_offset) as kafka_offset
    from {{source(source_,table_)}} source_
     {% if is_incremental() %}
        where kafka_offset >= (select max(kafka_offset) from {{ this }} where kafka_partition = source_.kafka_partition)
        and {{ predicate_ }}

    {% else %}
        where
        {{ predicate_ }}
    {% endif %}

    {{dbt_utils.group_by(num_of_columns)}}

  )
  , dedup as (
    select
        *,
    {% if use_window_ %}
       LAG(kafka_offset,1,-1) OVER (PARTITION BY
        {% for unique_key in unique_key_ %}
              {{ unique_key }} {% if not loop.last %},{% endif %}
            {% endfor %}
            ORDER BY kafka_offset desc) as last_kafka_offset,
    {% endif %}
       --current_timestamp(6) as meta_load_dts
       cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts
    from base
) , final as (
    select *
    from dedup
    {% if use_window_ %}
     where last_kafka_offset = -1
    {% endif %}
)
    select *,
     '{{invocation_id}}' as meta_invocation_id,
      current_timestamp(6) as meta_invocation_dts
    from final
{% endmacro %}


{#- deduplicate bounded using window function, by far slowest one -#}

{% macro deduplicate_bounded(table_,source_='dbo', partition_offset_delta=10000000) %}
{% if is_incremental() %}
WITH bounds AS (
    SELECT
        max(kafka_offset) AS max_wm,
        kafka_partition
    FROM {{ this }}
    GROUP BY kafka_partition
),
{% else %}
WITH bounds AS (
    SELECT
        0 AS max_wm,
        kafka_partition
    FROM {{source(source_,table_)}}
    GROUP BY kafka_partition
),
{% endif %}
base AS (
    SELECT *
    FROM (SELECT t.*,
          LAG(kafka_offset, 1, -1) OVER(PARTITION BY id ORDER BY kafka_offset DESC) AS rn
            FROM {{source(source_,table_)}} t
          INNER JOIN
            bounds
          ON
              t.kafka_partition = bounds.kafka_partition
          WHERE
              kafka_offset BETWEEN bounds.max_wm AND bounds.max_wm + {{ partition_offset_delta }}
         )
    WHERE rn = -1
)
SELECT * FROM base
{% endmacro %}
