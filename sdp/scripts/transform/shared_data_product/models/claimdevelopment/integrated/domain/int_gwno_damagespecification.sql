{{
  config(
    materialized = 'table',
    )
}}

with int_gwno_claim_raw_attributes as (
    select
    *
    from {{ ref('int_gwno_claim_raw_attributes') }}

), enr_gwno_cctl_damagelocation_tco as (
    select
    *
    from {{ ref('enr_gwno_cctl_damagelocation_tco') }}

), enr_gwno_cctl_damagesource_tco as (
    select
    *
    from {{ ref('enr_gwno_cctl_damagesource_tco') }}


), enr_gwno_cctl_damagecause_tco as (
    select
    *
    from {{ ref('enr_gwno_cctl_damagecause_tco') }}

), combine as (
    select 
    int_gwno_claim_raw_attributes.claim_id, 
    enr_gwno_cctl_damagelocation_tco.typecode damagelocation_typecode,
    enr_gwno_cctl_damagelocation_tco.l_nb_no damagelocation_name,
    enr_gwno_cctl_damagesource_tco.typecode damagesource_typecode,
    enr_gwno_cctl_damagesource_tco.l_nb_no damagesource_name,
    enr_gwno_cctl_damagecause_tco.typecode damagecause_typecode,
    enr_gwno_cctl_damagecause_tco.l_nb_no damagecause_name
    from 
    int_gwno_claim_raw_attributes
    left join
    enr_gwno_cctl_damagelocation_tco
    on int_gwno_claim_raw_attributes.damagelocation_tco = enr_gwno_cctl_damagelocation_tco.id
    left join
    enr_gwno_cctl_damagesource_tco
    on int_gwno_claim_raw_attributes.damagesource_tco = enr_gwno_cctl_damagesource_tco.id
    left join
    enr_gwno_cctl_damagecause_tco
    on int_gwno_claim_raw_attributes.damagecause_tco = enr_gwno_cctl_damagecause_tco.id    


), final as (
    select 
    *
    from
    combine
)

select * from final
