{% macro convert_string_to_timestamp(date_string) %}

{# Datetime strings coming from any datetime-char attribute in Tryg360 may have an inconsistent format depending on the source. #}
{# This macro converts from any of the below formats to a consistent TIMESTAMP(6), example: 2024-01-01 16:52:00.884 #}
{# 2023-01-12 19:56 #}
{# 2023-01-12T19:56 #}
{# 2020-10-02 00:00:00 #}
{# 2020-10-02T00:00:00 #}
{# 2024-01-04 16:52:00.884 #}
{# 2024-01-04T16:52:00.884 #}

cast(
date_parse(substr({{date_string}}, 1, 10)||' '||
    case
        when length(substr({{date_string}}, 12, 12)) = 12
            then substr({{date_string}}, 12, 12)
        when length(substr({{date_string}}, 12, 12)) = 8
            then rpad(substr({{date_string}}, 12, 12),12,'.000')
        when length(substr({{date_string}}, 12, 12)) = 5
            then rpad(substr({{date_string}}, 12, 12),12,':00.000')
        else null
    end
    , '%Y-%m-%d %H:%i:%s.%f') as timestamp(6))

{% endmacro %}
