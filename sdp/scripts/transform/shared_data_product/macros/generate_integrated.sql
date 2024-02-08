

{% macro append_dts(list_) %}
    {%- set list = [] -%}
  {% for item in list_ %}
    {%- do list.append(item ~ '.meta_load_dts') -%}
  {% endfor %}
  {{ return(list) }}
{% endmacro %}

{% macro greatest_coalesce(list_in) %}


  {%- set list = append_dts(list_in) -%}
  greatest(
  {%- for i in range(0, list | length) -%}
    {%- set rotated_list = list[i:] + list[:i] -%}


     {%- set combination = ', '.join(rotated_list) -%}
     coalesce({{combination}})
     {%- if not loop.last %}, {% endif %}

  {%- endfor -%}

  )

{% endmacro %}



{% macro extract_last_segment(input_string) %}
  {%- set segments = input_string.split('_') -%}
  {%- if 'jt' in input_string and segments | length > 2 -%}
    {{ '_'.join(segments[-3:]) }}
  {%- else -%}
    {{ segments[-1] if segments | length > 1 else input_string }}
  {%- endif -%}
{% endmacro %}


--exctract values from list of dictionaries [{key,value},{key,value}]
{% macro extract_values_from_list_of_dicts(list_of_dicts) %}
  {%- set values = [] -%}

  {%- for item in list_of_dicts -%}
    {%- set key, value = item -%}

    {%- do values.append(value) -%}
  {%- endfor -%}
  {{ return(values) }}
{% endmacro %}

{% macro filter_strings_without_meta(input_list) %}
  {%- set filtered_list = [] -%}

  {%- for item in input_list -%}
    {%- if 'meta' not in item -%}
      {%- do filtered_list.append(item) -%}
    {%- endif -%}
  {%- endfor -%}

  {{ return(filtered_list) }}
{% endmacro %}

{% macro get_join_to_tables(list_of_joins_) %}
   {% set join_to_tables = [] %}

   {% for join_dict in list_of_joins_ %}
        {% for key, value in join_dict.items() %}
            {% if key == 'to' %}
                {% do join_to_tables.append(value)  %}
            {% endif %}
        {% endfor %}
    {% endfor %}

    {{return(join_to_tables)}}
{% endmacro %}













{% macro create_joins(yaml_dict_, column_metadata_={}) %}
{#- Step 0 set the trasnformation metadata, provide the name of macros that will perform transformations on a given column -#}
{% set column_metadata = column_metadata_%}
{% set transformations = yaml_dict_['models'][0]['meta']['transformations'] %}
{{ log('transformations: ' ~ transformations, info=True) }}
{#- Step1 set the base table name by traversing yaml-dict. Get the firs element of yaml dict and then first -#}
{#- element of the list and the name by the key -#}
{#-  {'models': [{'name': 't_enr_insuranceagreement', ...] -#}
{% set base = yaml_dict_['models'][0]['name'] %}
{#- Step2 set list of predicates. Get models element of yaml_dict_, a list. Then first element of the list -#}
{#- which is dict and get the predicate_list by the key -#}
{#-  {'models': [{'name': 't_enr_insuranceagreement', 'meta': {'hidden': False,....'predicate':[{'field:'}] -#}
{% set predicate_list = yaml_dict_['models'][0]['meta']['predicate']%}
{#- Step 3 get list of join to tables [{'to': 'enr_txagreementadministrativeactivity',...}]}, {'to': 'enr_insuranceagreementstatus'...    -#}
{#- will return join_to_tables , ['enr_txagreementadministrativeactivity', 'enr_insuranceagreementstatus']  -#}
{{ log('predicate_list: ' ~ predicate_list, info=True) }}
{% set list_of_joins = yaml_dict_['models'][0]['meta']['joins'] %}
{% set join_to_tables = get_join_to_tables(list_of_joins) %}



{#- Step 4 create dict of join types and dict of join on -#}
{#- {'enr_txagreementadministrativeactivity': 'left', 'enr_insuranceagreementstatus': 'left'} -#}
{% set join_types_dict = get_join_types(list_of_joins) %}
{% set join_types_dict2 = get_join_types(list_of_joins) %}

{#- Step 5 crete dict with join on  -#}
{#- {'t_enr_txagreementadministrativeactivity': [{'from_field': 't_enr_insuranceagreement.insuranceagreement_id', 'exp': '=', 'to_field': 't_enr_txagreementadministrativeactivity.insuranceagreement_fk'}],.....} -#}
{% set join_on_dict = get_join_on_dict(list_of_joins)  %}
{% set dts_tables = [] %}


{% for item in join_to_tables %}
{% do dts_tables.append(item) %}
{% endfor %}
{% do dts_tables.append(base) %}


{% for key, value in join_on_dict.items() %}

{% endfor %}

with {{base}} as (
    select
     {% for column_ in extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(base))) %}
    {{column_}}
    {%- if not loop.last %}, {% endif %}
 {% endfor %}
    from {{ ref(base) }}
),
{% for table_ in join_to_tables %}

 {{ table_}} as (
    select
       {% for column_ in extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(table_))) %}
    {{column_}}
    {%- if not loop.last %}, {% endif %}
 {% endfor %}
    from {{ ref(table_) }}
 )  {%- if not loop.last %}, {% endif %}
{% endfor %}
, final_join as (
    select
    {% for column_ in filter_strings_without_meta(extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(base)))) %}
                    {{ base}}.{{column_}} ,
            {% endfor %}
    {% for table_ in join_to_tables %}
            {% for column_ in filter_strings_without_meta(extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(table_)))) %}
                    {{ table_ }}.{{column_}}
                {%- if not loop.last %}, {% endif %}
            {% endfor %}
        {%- if not loop.last %}, {% endif %}
    {% endfor %},
     {{ greatest_coalesce(dts_tables) }} as meta_load_dts
    from {{base}}
    {% for key, value in join_on_dict.items() %}
        {{join_types_dict[key]}} join {{key}} on


        {% for item in value %}


            {%- if not loop.first %} {{item.operator}} {% endif %}
            {{item.from_field}} {{item.exp}} {{item.to_field}}

         {% endfor %}

    {% endfor %}
     where
    {% if predicate_list|length==0 or predicate_list[0]['field'] is none %}
        1=1

    {% else %}

        {% for predicate_dict in predicate_list %}


            {% for key, value in predicate_dict.items() -%}

                {{value}}
            {% endfor -%}

        {% endfor %}
    {% endif %}
)

select
    *
    {% if transformations %}
     {{ log('Transformations', info=True) }}
     ,  {{ column_metadata['calculate_date_add']['function'](*column_metadata['calculate_date_add']['arguments']) }} as {{column_metadata['calculate_date_add']['alias']}}
    {% endif %}

 from final_join

{% endmacro %}


{% macro create_incremental_joins(yaml_dict_) %}
{#- Step1 set the base table name by travering yaml-dict. Get the firs element of yaml dict and then first -#}
{#- element of the list and the name by the key -#}
{#-  {'models': [{'name': 't_enr_insuranceagreement', ...] -#}
{% set base = yaml_dict_['models'][0]['name'] %}
{#- Step2 set list of predicates. Get models element of yaml_dict_, a list. Then first element of the list -#}
{#- which is dict and get the predicate_list by the key -#}
{#-  {'models': [{'name': 't_enr_insuranceagreement', 'meta': {'hidden': False,....'predicate':[{'field:'}] -#}
{% set predicate_list = yaml_dict_['models'][0]['meta']['predicate']%}
{#- Step 3 get list of join to tables [{'to': 'enr_txagreementadministrativeactivity',...}]}, {'to': 'enr_insuranceagreementstatus'...    -#}
{#- will return join_to_tables , ['enr_txagreementadministrativeactivity', 'enr_insuranceagreementstatus']  -#}
{{ log('predicate_list: ' ~ predicate_list, info=True) }}
{% set list_of_joins = yaml_dict_['models'][0]['meta']['joins'] %}
{% set join_to_tables = get_join_to_tables(list_of_joins) %}



{#- Step 4 create dict of join types and dict of join on -#}
{#- {'enr_txagreementadministrativeactivity': 'left', 'enr_insuranceagreementstatus': 'left'} -#}
{% set join_types_dict = get_join_types(list_of_joins) %}
{% set join_types_dict2 = get_join_types(list_of_joins) %}

{#- Step 5 crete dict with join on  -#}
{#- {'t_enr_txagreementadministrativeactivity': [{'from_field': 't_enr_insuranceagreement.insuranceagreement_id', 'exp': '=', 'to_field': 't_enr_txagreementadministrativeactivity.insuranceagreement_fk'}],.....} -#}
{% set join_on_dict = get_join_on_dict(list_of_joins)  %}
{% set dts_tables = [] %}


{% for item in join_to_tables %}
{% do dts_tables.append(item) %}
{% endfor %}
{% do dts_tables.append(base) %}


{% for key, value in join_on_dict.items() %}

{% endfor %}

with {{base}} as (
    select
     {% for column_ in extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(base))) %}
    {{column_}}
    {%- if not loop.last %}, {% endif %}
 {% endfor %}
    from {{ ref(base) }}
),
{% for table_ in join_to_tables %}

 {{ table_}} as (
    select
       {% for column_ in extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(table_))) %}
    {{column_}}
    {%- if not loop.last %}, {% endif %}
 {% endfor %}
    from {{ ref(table_) }}
 )  {%- if not loop.last %}, {% endif %}
{% endfor %}
, final_join as (
    select
    {% for column_ in filter_strings_without_meta(extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(base)))) %}
                    {{ base}}.{{column_}} ,
            {% endfor %}
    {% for table_ in join_to_tables %}
            {% for column_ in filter_strings_without_meta(extract_values_from_list_of_dicts(get_renamed_columns(extract_last_segment(table_)))) %}
                    {{ table_ }}.{{column_}}
                {%- if not loop.last %}, {% endif %}
            {% endfor %}
        {%- if not loop.last %}, {% endif %}
    {% endfor %},
     {{ greatest_coalesce(dts_tables) }} as meta_load_dts
    from {{base}}
    {% for key, value in join_on_dict.items() %}
        {{join_types_dict[key]}} join {{key}} on


        {% for item in value %}


            {%- if not loop.first %} {{item.operator}} {% endif %}
            {{item.from_field}} {{item.exp}} {{item.to_field}}

         {% endfor %}

    {% endfor %}
     where
    {% if predicate_list|length==0 or predicate_list[0]['field'] is none %}
        1=1

    {% else %}

        {% for predicate_dict in predicate_list %}


            {% for key, value in predicate_dict.items() -%}

                {{value}}
            {% endfor -%}

        {% endfor %}
    {% endif %}

)

select *
from final_join

{% if is_incremental() %}
  where date_diff('day',meta_load_dts,current_date) <= 2
      --date_diff('hour',meta_load_dts,current_timestamp) <= 2867
{% endif %}

{% endmacro %}


{% macro get_join_types(list_of_joins_) %}
    {% set join_types_dict = {} %}
    {% for i in range(0, list_of_joins_ | length) %}
        {% set join_dict = list_of_joins_[i] %}

        {% set join_to_table = join_dict['to'] %}
        {% do join_types_dict.update({join_to_table:join_dict['type']}) %}

    {% endfor %}

    {{ return(join_types_dict) }}
{% endmacro %}

{% macro get_join_on_dict(list_of_joins_) %}
    {% set join_on_dict = {} %}
    {% for i in range(0, list_of_joins_ | length) %}

        {% set join_dict = list_of_joins_[i] %}
        {% set join_to_table = join_dict['to'] %}
        {% do join_on_dict.update({join_to_table:join_dict['join_on']})  %}

    {% endfor %}

    {{return(join_on_dict)}}
{% endmacro %}