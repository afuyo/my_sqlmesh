{{
  config(
    materialized = 'table',
    )
}}

with enr_coverage as (
    select
    *
    from {{ ref('enr_coverage') }}
    where coverage_txmetasource = 'PMS'
    and coverage_txmetachange != 'Delete'

), enr_structuralcomponent_object as (
    select
    structuralcomponent_id,
    structuralcomponent_identifier,
    structuralcomponent_txmetachange,
    structuralcomponent_txmetasource,
    structuralcomponent_typename,
    structuralcomponent_structuralComponent_includingagreementbaseid
    from {{ ref('enr_structuralcomponent') }}
    where structuralcomponent_typename = 'OBJECT'
    and structuralcomponent_txmetasource = 'PMS'
    and structuralcomponent_txmetachange != 'Delete'

), enr_structuralcomponent_productagreementlocation as (
    select
    structuralcomponent_id,
    structuralcomponent_identifier,
    structuralcomponent_txmetachange,
    structuralcomponent_txmetasource,
    structuralcomponent_typename,
    structuralcomponent_insuranceagreement_includingagreementbaseid
    from {{ ref('enr_structuralcomponent') }}
    where structuralcomponent_typename = 'PRODUCT AGREEMENT LOCATION'
    and structuralcomponent_txmetasource = 'PMS'
    and structuralcomponent_txmetachange != 'Delete'

), enr_insuranceagreement_productagreement as (
    select
    insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart,
    insuranceagreement_id,
    insuranceagreement_identifier,
    insuranceagreement_insuranceagreement_includingagreementid,
    insuranceagreement_name,
    insuranceagreement_productspecification_isbasedonspecificationid,
    insuranceagreement_txchange,
    insuranceagreement_txsource,
    insuranceagreement_typename,
    insuranceagreement_version
    from {{ ref('enr_identifier_insuranceagreement') }}
    where insuranceagreement_typename = 'PRODUCT AGREEMENT'
    and insuranceagreement_txsource = 'PMS'
    and insuranceagreement_txchange != 'Delete'

), enr_insuranceagreement_versionedagreement as (
    select
    insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart,
    insuranceagreement_id,
    insuranceagreement_identifier,
    insuranceagreement_name,
    insuranceagreement_txchange,
    insuranceagreement_txsource,
    insuranceagreement_typename,
    insuranceagreement_version
    from {{ ref('enr_identifier_insuranceagreement') }}
    where insuranceagreement_typename = 'Versioned Agreement'
    and insuranceagreement_txsource = 'PMS'
    and insuranceagreement_txchange != 'Delete'

), enr_coveragespecification as (
    select
    *
    from {{ ref('enr_coveragespecification') }}
    where coveragespecification_txmetasource = 'PMS'
    and coveragespecification_txmetachange != 'Delete'

), enr_productspecification_product as (
    select
    productspecification_id,
    productspecification_name,
    productspecification_productcode
    from {{ ref('enr_productspecification') }}
    where productspecification_txmetasource = 'PMS'
    and productspecification_typename = 'PRODUKTNR'

), enr_productspecification_productgroup as (
    select
    productspecification_id,
    productspecification_name,
    productspecification_productcode
    from {{ ref('enr_productspecification') }}
    where productspecification_txmetasource = 'PMS'
    and productspecification_typename = 'PRODUKTGRUPPE'

), enr_productassociation as (
    select
    *
    from {{ ref('enr_productassociation') }}
    where productassociation_txmetasource = 'PMS'

), int_insuranceagreementrole_owner as (
    select
    *
    from {{ ref('int_insuranceagreementrole_owner') }}    

), final as (
    select
    enr_coverage.coverage_id,
    enr_coverage.coverage_identifier,
    enr_coverage.coverage_version,
    enr_coverage.coverage_effectiveperiodstart,
    enr_coverage.coverage_effectiveperiodend,
    enr_coverage.coverage_txmetasource,

    enr_coveragespecification.coveragespecification_productcode,
    enr_coveragespecification.coveragespecification_name,

    enr_structuralcomponent_object.structuralcomponent_identifier object_structuralcomponent_identifier,
    enr_structuralcomponent_object.structuralcomponent_id object_structuralcomponent_id,
    enr_structuralcomponent_object.structuralcomponent_typename object_structuralcomponent_typename,
    enr_structuralcomponent_object.structuralcomponent_structuralComponent_includingagreementbaseid object_structuralcomponent_structuralComponent_includingagreementbaseid,
    
    enr_structuralcomponent_productagreementlocation.structuralcomponent_identifier productagreementlocation_structuralcomponent_identifier,
    enr_structuralcomponent_productagreementlocation.structuralcomponent_id productagreementlocation_structuralcomponent_id,
    enr_structuralcomponent_productagreementlocation.structuralcomponent_typename productagreementlocation_structuralcomponent_typename,
    enr_structuralcomponent_productagreementlocation.structuralcomponent_insuranceagreement_includingagreementbaseid productagreementlocation_structuralcomponent_insuranceagreement_includingagreementbaseid,

    enr_insuranceagreement_productagreement.insuranceagreement_identifier productagreement_insuranceagreement_identifier,
    enr_insuranceagreement_productagreement.insuranceagreement_version productagreement_insuranceagreement_version,
    enr_insuranceagreement_productagreement.insuranceagreement_effectiveperiodstart productagreement_insuranceagreement_effectiveperiodstart,
    enr_insuranceagreement_productagreement.insuranceagreement_effectiveperiodend productagreement_insuranceagreement_effectiveperiodend,

    enr_productspecification_product.productspecification_productcode product_productspecification_productcode,
    enr_productspecification_product.productspecification_name product_productspecification_name,
    enr_productspecification_productgroup.productspecification_productcode productgroup_productspecification_productcode,
    enr_productspecification_productgroup.productspecification_name productgroup_productspecification_name,
    
    enr_insuranceagreement_versionedagreement.insuranceagreement_identifier versionedagreement_insuranceagreement_identifier,
    enr_insuranceagreement_versionedagreement.insuranceagreement_version versionedagreement_insuranceagreement_version,
    enr_insuranceagreement_versionedagreement.insuranceagreement_id versionedagreement_insuranceagreement_id,
    enr_insuranceagreement_versionedagreement.insuranceagreement_effectiveperiodstart versionedagreement_insuranceagreement_effectiveperiodstart,
    enr_insuranceagreement_versionedagreement.insuranceagreement_effectiveperiodend versionedagreement_insuranceagreement_effectiveperiodend,

    int_insuranceagreementrole_owner.partyroleinagreement_partyroleinagreementkind,
    int_insuranceagreementrole_owner.partyname_givenname,
    int_insuranceagreementrole_owner.partyname_surname,
    int_insuranceagreementrole_owner.partyname_fullname,
    int_insuranceagreementrole_owner.assignedidentifier_identifier

    from
    enr_coverage
    left join
    enr_structuralcomponent_object
    on enr_coverage.coverage_structuralcomponent_includingagreementbaseid = enr_structuralcomponent_object.structuralcomponent_id
    left join
    enr_structuralcomponent_productagreementlocation
    on enr_structuralcomponent_object.structuralcomponent_structuralComponent_includingagreementbaseid = enr_structuralcomponent_productagreementlocation.structuralcomponent_id
    left join
    enr_insuranceagreement_productagreement
    on enr_structuralcomponent_productagreementlocation.structuralcomponent_insuranceagreement_includingagreementbaseid = enr_insuranceagreement_productagreement.insuranceagreement_id
    left join
    enr_insuranceagreement_versionedagreement
    on enr_insuranceagreement_productagreement.insuranceagreement_insuranceagreement_includingagreementid = enr_insuranceagreement_versionedagreement.insuranceagreement_id
    left join
    enr_coveragespecification
    on enr_coverage.coverage_coveragespecification_isbasedonspecificationid = enr_coveragespecification.coveragespecification_id
    left join
    enr_productspecification_product
    on enr_insuranceagreement_productagreement.insuranceagreement_productspecification_isbasedonspecificationid = enr_productspecification_product.productspecification_id
    left join
    enr_productassociation
    on enr_productspecification_product.productspecification_id = enr_productassociation.productassociation_productspecification_associatedproductspecificationbaseid
    left join
    enr_productspecification_productgroup
    on enr_productassociation.productassociation_productspecification_includingproductspecificationbaseid = enr_productspecification_productgroup.productspecification_id
    left join
    int_insuranceagreementrole_owner
    on enr_insuranceagreement_versionedagreement.insuranceagreement_id = int_insuranceagreementrole_owner.insuranceagreement_id
)

select * from final