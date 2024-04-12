{{
  config(
    materialized = 'table',
    )
}}

with coverage as (
    select
    *
    from {{ ref('int_coverage') }}

), insuranceagreement as (
    select
    *
    from {{ ref('int_insuranceagreement') }}

), insuranceagreementrole_owner as (
    select
    *
    from {{ ref('int_insuranceagreementrole_owner') }}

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
    object_identifier,
    product_agreement_location_identifier,
    product_insuranceagreement_effectiveperiodend,
    product_insuranceagreement_effectiveperiodstart,
    product_insuranceagreement_identifier,
    product_insuranceagreement_version,
    productspecification_productcode,
    productspecification_name,
    productgroupspecification_productcode,
    productgroupspecification_name,
    versioned_insuranceagreement_effectiveperiodend,
    versioned_insuranceagreement_effectiveperiodstart,
    versioned_insuranceagreement_identifier,
    versioned_insuranceagreement_version,
    partyroleinagreement_partyroleinagreementkind,
    --partyroleinagreement_typename,
    --party_id,
    --partyname_txmetasource,
    partyname_givenname,
    partyname_surname,
    partyname_fullname,
    assignedidentifier_identifier,
    versioned_insuranceagreement_id
    from
    coverage
    left join
    insuranceagreement
    on coverage.structuralcomponent_includingagreementbaseagreementbasekey = insuranceagreement.product_insuranceagreement_id
    left join
    insuranceagreementrole_owner
    on insuranceagreement.versioned_insuranceagreement_id = insuranceagreementrole_owner.insuranceagreement_id
)

select * from final
