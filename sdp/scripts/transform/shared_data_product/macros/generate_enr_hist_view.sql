{% macro generate_enr_hist_view(table_, partition_key_) %}

--{% set results = get_table_columns(table_) %}
{% set columns = get_renamed_columns(table_) %}

with source as (
select * from {{ref('stg_'+table_)}}


),
staging as(
select
   {% for col in columns %}
          {{col[0]}} as {{col[1]}}

          {%- if not loop.last %},
          {% endif -%}

     {% endfor %}
  ,meta_load_dts as meta_valid_from_dts
from
    source
),
historized as (
select
     *
   -- ,COALESCE(lag(meta_valid_from_dts) over (partition by {{partition_key_}} order by meta_valid_from_dts desc),'9999-12-31T00:00:00.000') as meta_valid_to_dts
    ,lag(meta_valid_from_dts) over (partition by {{partition_key_}} order by meta_valid_from_dts desc) as meta_valid_to_dts

from
    staging
),
final as (
  select
   *
  from
  historized
)
 select
   *
 from
   final

{% endmacro %}