{% macro generate_enr_view(table_) %}

{% set columns = get_renamed_columns(table_, filter_="1=1") %}

with source as (
select * from {{ref('stg_'+table_)}}
where
{{filter_}}

),
renamed as(
select
     {% for col in columns %}
          {{col[0]}} as {{col[1]}}

          {%- if not loop.last %},
          {% endif -%}

     {% endfor %}

from
    source
),
final as (
  select
    *
  from
   renamed
)
 select
   *
 from
   final

{% endmacro %}