{% macro session_retry_policy() %}

    {%- set sql -%}
        set session retry_policy = 'NONE';
    {%- endset -%}

    {%- do run_query(sql) -%}

{%- endmacro -%}
