 {% macro get_renamed_columns(table_) %}
 {% call statement('table_columns', fetch_result=True) %}
 select
     source_name,
     target_name
  --from iceberg.default.all_cols_renamed
  from  {{ ref('all_cols_renamed') }}


 where tab_name = '{{table_}}'
 {% endcall %}


 {% set results = load_result('table_columns') %}


 {% if execute %}
  {% set columns = results['data']%}

  {% else %}
  {% set columns = '' %}
 {% endif %}

 {{ return(columns) }}
{% endmacro %}

