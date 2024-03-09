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