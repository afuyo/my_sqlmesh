{{
  config(
    materialized = 'table',
    )
}}

with sc_object as (
    select
    structuralcomponent_id object_id,
    structuralcomponent_identifier object_identifier,
    structuralcomponent_txmetachange object_txmetachange,
    structuralcomponent_txmetasource object_txmetasource,
    --structuralcomponent_txmetastarteventtime object_txmetastarteventtime,
    structuralcomponent_typename object_typename,
    structuralcomponent_includingagreementbaseagreementbasekey object_includingagreementbaseagreementbasekey
    from {{ ref('enr_structuralcomponent') }}
    where structuralcomponent_typename = 'OBJECT'
    and structuralcomponent_txmetasource = 'PMS'
    and structuralcomponent_txmetachange != 'Delete'

), final as (
    select
    *
    from
    sc_object
)

select * from final
