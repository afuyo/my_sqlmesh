{% macro gw_claim_automated_users() %}

    -- Identify which users are automated users (and not an actual claim handler)
    {% set automated_users = "('PU','SKADEHUB_USER','ELCARE_TECH_USER','EHFINVOICEFEE_USER','SOFUS_TECHUSER','TECHUSER','DOCUSER','EHFHEALTH_USER','UNILAB_TECH_USER','IN4MO_TECHUSER','MONITORUSER','SU','VIKING_TECHUSER','SKADEHUB_PERSONUSER','HEALTHNO_AUTOUSER','SOA_TECHUSER','SYS','FOSSUSER','FGATECHU','DBS_USER','ALERIS_TECH_USER','PORTALUSER','AVIS_TECHUSER','SP_TECHUSER')" %}
    {% do return(automated_users) %}

{% endmacro %}



{% macro gw_digital_claims_notification_methods() %}

    -- Identify which notification methods qualify a claim as digital reported (= digital claim)
    {% set digital_claims_notification_methods = "('Internett', 'Viking', 'DBS', 'Falck', 'External')" %}
    {% do return(digital_claims_notification_methods) %}

{% endmacro %}

