{% macro calculate_date_add(product_nr, meta_load_dts) %}
    date_add(
        'millisecond',
        (ROW_NUMBER() OVER (partition by {{ product_nr }} ORDER BY {{ meta_load_dts }}) - 1) % 1000,
        {{ meta_load_dts }}
    )
{% endmacro %}

{% macro calculate_date_add2() %}
    date_add(
        'millisecond',
        (ROW_NUMBER() OVER (partition by identifier  ORDER BY  meta_load_dts ) - 1) % 1000, meta_load_dts
    )
{% endmacro %}

{% macro calculate_date_add_by_version(product_nr, meta_load_dts) %}
    date_add(
        'millisecond',
        (ROW_NUMBER() OVER (partition by {{ product_nr }} ORDER BY version desc) - 1) % 1000,
        {{ meta_load_dts }}
    )
{% endmacro %}