{% macro generate_int_view(table_) %}

{% set columns = get_renamed_columns(table_) %}

with source as (
select * from {{ref('int_'+table_)}}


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


{% macro generate_int_enr_view(table_) %}

{% set columns = get_renamed_columns(table_) %}

with source as (
--select * from {{ref('int_'+table_)}}
select * from {{ref('int_inc_demo_'+table_)}}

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