{{
  config(
    materialized = 'table',
    )
}}

with sc_objectproductagreementlocation as (
    select
    *
    from {{ ref('int_sc_objectproductagreementlocation') }}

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
    coverage_includingagreementbaseagreementbasekey,
    structuralcomponent_includingagreementbaseagreementbasekey
    from
    coverage
    left join
    coveragespecification
    on coverage.coverage_coveragespecification_isbasedonspecificationid = coveragespecification.coveragespecification_id
    left join
    sc_objectproductagreementlocation
    on coverage.coverage_includingagreementbaseagreementbasekey = sc_objectproductagreementlocation.object_id
)

select * from final
