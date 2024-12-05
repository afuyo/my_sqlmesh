{% macro gw_claim_automated_users() %}

    -- Identify which users are automated users (and not an actual claim handler)
    {% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER','CLOUD_SYS','DEFAULTUSER','EXTUSER','SERVICEUSER','UAUSER','IAM_USER','MONITORUSER','CLAIMS_AUTOPILOT')" %}
    {% do return(automated_users) %}

{% endmacro %}



{% macro gw_digital_claims_notification_methods() %}

    -- Identify which notification methods qualify a claim as digital reported (= digital claim)
    {% set digital_claims_notification_methods = "('Internett', 'Viking', 'DBS', 'Falck', 'External', 'Skadehub')" %}
    {% do return(digital_claims_notification_methods) %}

{% endmacro %}


{% macro gw_health_products_stp_override() %}

    -- STP calculations for some health products deviates from the ordinary STP calculcation approach. These are the list of product codes.
    {% set health_products_stp_override = "('208', '540', '542', '557')" %}
    {% do return(health_products_stp_override ) %}

{% endmacro %}


{% macro gw_health_lob_stp_override() %}

    -- STP calculations for some health products deviates from the ordinary STP calculcation approach.
    {% set gw_health_lob_stp_override= "'%HEALTH%'" %}
    {% do return(gw_health_lob_stp_override) %}

{% endmacro %}


{% macro gw_health_products_create_close_limit() %}

    -- The override rule for health product STP calculcation require that the the time between the claim 
    -- create and close activities is less then gw_health_products_create_close_limit number of hours.
    {% set gw_health_products_create_close_limit = "12" %}
    {% do return(gw_health_products_create_close_limit) %}

{% endmacro %}


{% macro gw_activity_duration_cap_limit() %}

    -- When measuring activity duration only take into account activities
    -- that are less then or equal to gw_activity_duration_cap_limit number of seconds.
    {% set gw_activity_duration_cap_limit = "900" %}
    {% do return(gw_activity_duration_cap_limit) %}

{% endmacro %}


{% macro gw_activity_count_minimum() %}

    -- When calculating an average duration of manual activities to be used as an equivalent average 
    -- for automated activities in weighted automation calculations, only consider averages
    -- that are based on at least gw_activity_count_minimum number of activities.
    {% set gw_activity_count_minimum = "100" %}
    {% do return(gw_activity_count_minimum) %}

{% endmacro %}


{% macro gw_activity_average_duration_period() %}

    -- When calculating an average duration of manual activities to be used as an equivalent average 
    -- for automated activities in weighted automation calculations, only consider activies 
    -- performed the last gw_activity_average_duration_period number of months.
    {% set gw_activity_average_duration_period = "4" %}
    {% do return(gw_activity_average_duration_period) %}

{% endmacro %}


{% macro gw_raw_database_and_schema() %}

    {% set gw_raw_database_and_schema = "raw.dbo" %}
    {% do return(gw_raw_database_and_schema) %}

{% endmacro %}