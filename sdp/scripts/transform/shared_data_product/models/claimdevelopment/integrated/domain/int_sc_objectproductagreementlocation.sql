{{
  config(
    materialized = 'table',
    )
}}

with sc_object as (
    select
    *
    from {{ ref('int_sc_object') }}

), sc_productagreementlocation as (
    select
    *
    from {{ ref('int_sc_productagreementlocation') }}

), final as (
    select
    object_id,
    object_identifier,
    product_agreement_location_id,
    product_agreement_location_identifier,
    structuralcomponent_insuranceagreement_includingagreementbaseid
    from
    sc_object
    left join
    sc_productagreementlocation
    on sc_object.object_structuralcomponent_includingagreementbaseid = sc_productagreementlocation.product_agreement_location_id
)

select * from final
