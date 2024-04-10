{{
  config(
    materialized = 'table',
    )
}}

with versionedagreement as (
    select
    insuranceagreement_effectiveperiodend versioned_insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart versioned_insuranceagreement_effectiveperiodstart,
    insuranceagreement_id versioned_insuranceagreement_id,
    insuranceagreement_identifier versioned_insuranceagreement_identifier,
    insuranceagreement_name versioned_insuranceagreement_name,
    insuranceagreement_txmetachange versioned_insuranceagreement_txmetachange,
    insuranceagreement_txmetasource versioned_insuranceagreement_txmetasource,
    --insuranceagreement_txmetastarteventtime versioned_insuranceagreement_txmetastarteventtime,
    insuranceagreement_typename versioned_insuranceagreement_typename,
    insuranceagreement_version versioned_insuranceagreement_version
    from {{ ref('enr_insuranceagreement') }}
    where insuranceagreement_typename = 'Versioned Agreement'
    and insuranceagreement_txmetasource = 'PMS'
    and insuranceagreement_txmetachange != 'Delete'


), productagreement as (
    select
    insuranceagreement_effectiveperiodend product_insuranceagreement_effectiveperiodend,
    insuranceagreement_effectiveperiodstart product_insuranceagreement_effectiveperiodstart,
    insuranceagreement_id product_insuranceagreement_id,
    insuranceagreement_identifier product_insuranceagreement_identifier,
    insuranceagreement_insuranceagreement_includingagreementid product_insuranceagreement_includingagreementid,
    insuranceagreement_name product_insuranceagreement_name,
    insuranceagreement_productspecification_isbasedonspecificationid productspecification_isbasedonspecificationid,
    insuranceagreement_txmetachange product_insuranceagreement_txmetachange,
    insuranceagreement_txmetasource product_insuranceagreement_txmetasource,
    --insuranceagreement_txmetastarteventtime product_insuranceagreement_txmetastarteventtime,
    insuranceagreement_typename product_insuranceagreement_typename,
    insuranceagreement_version product_insuranceagreement_version
    from {{ ref('enr_insuranceagreement') }}
    where insuranceagreement_typename = 'PRODUCT AGREEMENT'
    and insuranceagreement_txmetasource = 'PMS'
    and insuranceagreement_txmetachange != 'Delete'

), productspecification as (
    select
    productspecification_id,
    productspecification_name,
    productspecification_productcode
    from {{ ref('enr_productspecification') }}
    where productspecification_txmetasource = 'PMS'

), productgroupspecification as (
    select
    productspecification_id productgroupspecification_id,
    productspecification_name productgroupspecification_name,
    productspecification_productcode productgroupspecification_productcode
    from {{ ref('enr_productspecification') }}
    where productspecification_txmetasource = 'PMS'

), productassociation as (
    select
    *
    from {{ ref('enr_productassociation') }}
    where productassociation_txmetasource = 'PMS'

), final as (
    select
    product_insuranceagreement_id,
    product_insuranceagreement_effectiveperiodend,
    product_insuranceagreement_effectiveperiodstart,
    product_insuranceagreement_identifier,
    product_insuranceagreement_includingagreementid,
    product_insuranceagreement_txmetasource,
    product_insuranceagreement_version,
    productspecification_name,
    productspecification_productcode,
    productgroupspecification_name,
    productgroupspecification_productcode,
    versioned_insuranceagreement_effectiveperiodend,
    versioned_insuranceagreement_effectiveperiodstart,
    versioned_insuranceagreement_id,
    versioned_insuranceagreement_identifier,
    versioned_insuranceagreement_version
    from
    productagreement
    left join
    productspecification
    on productagreement.productspecification_isbasedonspecificationid = productspecification.productspecification_id
    left join
    productassociation
    on productspecification.productspecification_id = productassociation.productassociation_productspecification_associatedproductspecificationbaseid
    left join
    productgroupspecification
    on productassociation.productassociation_productspecification_includingproductspecificationbaseid = productgroupspecification.productgroupspecification_id
    left join
    versionedagreement
    on productagreement.product_insuranceagreement_includingagreementid = versionedagreement.versioned_insuranceagreement_id
)

select * from final
