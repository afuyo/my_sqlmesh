{{
  config(
    materialized = 'table',
    )
}}

with sc_productagreementlocation as (
    select
    structuralcomponent_id product_agreement_location_id,
    structuralcomponent_identifier product_agreement_location_identifier,
    structuralcomponent_txmetachange product_agreement_txmetachange,
    structuralcomponent_txmetasource product_agreement_txmetasource,
    --structuralcomponent_txmetastarteventtime product_agreement_location_txmetastarteventtime,
    structuralcomponent_typename product_agreement_location_typename,
    structuralcomponent_insuranceagreement_includingagreementbaseid
    from {{ ref('enr_structuralcomponent') }}
    where structuralcomponent_typename = 'PRODUCT AGREEMENT LOCATION'
    and structuralcomponent_txmetasource = 'PMS'
    and structuralcomponent_txmetachange != 'Delete'

), final as (
    select
    *
    from
    sc_productagreementlocation
)

select * from final
