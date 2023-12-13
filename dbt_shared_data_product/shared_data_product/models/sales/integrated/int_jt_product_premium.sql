{{
  config(
    materialized = 'table',
    )
}}

{% set yaml_string %}
version: 2

models:
  - name: enr_insuranceagreement
    meta:
      hidden: false
      # these joins are only to demonstrate the possibilities; the stg models will be hidden in BI tool;
      joins:
        - to: 'enr_jt_insuranceagreement_premium'
          type: left #inner, left, right, full
          join_on: #allows for multiple columns
            - from_field: enr_insuranceagreement.insuranceagreement_id # workaround waiting for proper fk
              exp: '=' #optional; default '='; '=','<>'
              to_field: enr_jt_insuranceagreement_premium.jt_insuranceagreement_fk
            #optional; default 'AND'; 'AND', 'OR' 'NOT'; TODO: grouping
        - to: 'enr_premium'
          type: left #inner, left, right, full
          join_on: #allows for multiple columns
            - from_field: enr_jt_insuranceagreement_premium.jt_premium_fk # workaround waiting for proper fk
              exp: '=' #optional; default '='; '=','<>'
              to_field: enr_premium.premium_id
       # - to: stg_product
        #  type: inner
         # join_on:
          #  - from_field: product_code
           #   exp: '='
            #  to_field: product_code
      predicate:
        - field: enr_premium.premium_typename
          exp: 'in' #optional; default '='; '=','<>','>','>'
          value: "('Policy_Level_Coverage_Net_Premium','HELÅRLIG-IALT-PRM')"
{% endset %}
{% set yaml_dict = fromyaml(yaml_string) %}

{{create_joins(yaml_dict)}}
