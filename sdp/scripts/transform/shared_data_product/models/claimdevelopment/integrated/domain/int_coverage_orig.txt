{{
  config(
    materialized = 'table',
    )
}}

with object as (
    select
    structuralcomponent_id object_id,
    structuralcomponent_identifier object_identifier,
    structuralcomponent_txmetachange object_txmetachange,
    structuralcomponent_txmetasource object_txmetasource,
    --structuralcomponent_txmetastarteventtime object_txmetastarteventtime,
    structuralcomponent_typename object_typename,
    structuralcomponent_structuralcomponent_includingagreementbaseid object_includingagreementbaseid
    from {{ ref('enr_structuralcomponent') }}
    where structuralcomponent_typename = 'OBJECT'
    and structuralcomponent_txmetasource = 'PMS'
    and structuralcomponent_txmetachange != 'Delete'

), product_agreement_location as (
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

), coverage as (
    select
    *
    from {{ ref('enr_coverage') }}
    where coverage_txmetasource = 'PMS'
    and coverage_txmetachange != 'Delete'

), coveragespecification as (
    select
    *
    from {{ ref('enr_coveragespecification') }}
    where coveragespecification_txmetasource = 'PMS'
    and coveragespecification_txmetachange != 'Delete'

), final as (
    select
    coverage_effectiveperiodend,
    coverage_effectiveperiodstart,
    coverage_id,
    coverage_identifier,
    coverage_version,
    coverage_txmetasource,
    coveragespecification_name,
    coveragespecification_productcode,
    object_id,
    object_identifier,
    product_agreement_location_id,
    product_agreement_location_identifier,
    structuralcomponent_insuranceagreement_includingagreementbaseid
    from
    coverage
    left join
    coveragespecification
    on coverage.coverage_coveragespecification_isbasedonspecificationid = coveragespecification.coveragespecification_id
    left join
    object
    on coverage.coverage_structuralcomponent_includingagreementbaseid = object.object_id
    left join
    product_agreement_location
    on object.object_includingagreementbaseid = product_agreement_location.product_agreement_location_id
)

select * from final
