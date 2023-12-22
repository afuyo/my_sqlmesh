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
        - to: enr_partyroleinagreement
          type: left #inner, left, right, full
          join_on: #allows for multiple columns
            - from_field: enr_insuranceagreement.insuranceagreement_id
              exp: '=' #optional; default '='; '=','<>'
              to_field: enr_partyroleinagreement.partyroleinagreement_insuranceagreement_fk
            #optional; default 'AND'; 'AND', 'OR' 'NOT'; TODO: grouping
        - to: enr_group
          type: left #inner, left, right, full
          join_on: #allows for multiple columns
            - from_field: enr_partyroleinagreement.playingpartypartykey
              exp: '=' #optional; default '='; '=','<>'
              to_field: enr_group.group_party_fk
            #optional; default 'AND'; 'AND', 'OR' 'NOT'; TODO: grouping
        - to: enr_groupmember
          type: left
          join_on:
            - from_field: enr_group.group_id
              exp: '='
              to_field: enr_groupmember.groupmembership_fk
        - to: enr_partyname
          type: left
          join_on:
            - from_field: enr_groupmember.groupmember_party_fk
              exp: '='
              to_field: enr_partyname.partyname_id
      predicate:
        - field: enr_partyroleinagreement.partyroleinagreementkind
          exp: '=' #optional; default '='; '=','<>','>','>'
          value: "'Seller'"
          optional: 'AND'
        - field: enr_partyroleinagreement.partyroleinagreementkind
          exp: '<>' #optional; default '='; '=','<>','>','>'
          value: "'Forsikringstager'"
{% endset %}
{% set yaml_dict = fromyaml(yaml_string) %}

{{create_joins(yaml_dict)}}
