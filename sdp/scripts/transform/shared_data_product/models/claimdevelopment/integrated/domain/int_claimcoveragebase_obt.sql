{{
  config(
    materialized = 'table',
    )
}}

with enr_lossnotification as (
    select
    *
    from {{ ref('enr_lossnotification') }}
    where lossnotification_txmetasource in ('GWNO','GWDK','PMS')
    and lossnotification_txmetachange <> 'Delete'

), enr_lossoccurrence as (
    select
    *
    from {{ ref('enr_lossoccurrence') }}
    where lossoccurrence_txmetasource in ('GWNO','GWDK','PMS')
    and lossoccurrence_txmetachange <> 'Delete'

), enr_claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('GWNO','GWDK','PMS')
    and claim_txmetachange <> 'Delete'

), enr_claimstatus as (
    select
    *
    from {{ ref('enr_claimstatus') }}
    where claimstatus_txmetasource in ('GWNO','GWDK','PMS')
    and claimstatus_txmetachange <> 'Delete'

), enr_claimcoverage as (
    select
    *
    from {{ ref('enr_claimcoverage') }}
    where claimcoverage_txmetasource in ('GWNO','GWDK','PMS')
    and claimcoverage_txmetachange <> 'Delete'

), enr_txclaimcoveragespecification  as (
    select
    *
    from {{ ref('enr_txclaimcoveragespecification') }}

), final as (
    select
    enr_lossnotification.lossnotification_id ,
    enr_lossnotification.lossnotification_lossoccurrence_describedlossoccurrenceid ,
    enr_lossnotification.lossnotification_method ,
    enr_lossnotification.lossnotification_receptiondatetime ,

    enr_lossoccurrence.lossoccurrence_datetime, 
    enr_lossoccurrence.lossoccurrence_id, 

    enr_claim.claim_creationdatetime, 
    enr_claim.claim_decisionreasondescription, 
    enr_claim.claim_effectiveperiodend, 
    enr_claim.claim_effectiveperiodstart, 
    enr_claim.claim_id, 
    enr_claim.claim_identifier, 
    enr_claim.claim_lossoccurrence_initiatinglossoccurrenceid, 
    enr_claim.claim_source, 
    enr_claim.claim_txstplevel, 
    enr_claim.claim_txtypecode, 
    enr_claim.claim_typename, 
    enr_claimstatus.claimstatus_claim_owningclaimid, 
    enr_claimstatus.claimstatus_code, 
    enr_claimstatus.claimstatus_id, 
    enr_claimstatus.claimstatus_name, 
    enr_claimstatus.claimstatus_txtypecode, 
    enr_claimstatus.claimstatus_typename, 

    enr_claimcoverage.claimcoverage_claim_includingclaimid, 
    enr_claimcoverage.claimcoverage_coverage_authorizingagreementcomponentid, 
    enr_claimcoverage.claimcoverage_txclaimcoveragespecification_basedonid, 
    enr_claimcoverage.claimcoverage_effectiveperiodend, 
    enr_claimcoverage.claimcoverage_id, 
    enr_claimcoverage.claimcoverage_identifier, 
    enr_claimcoverage.claimcoverage_change, 
    enr_claimcoverage.claimcoverage_txtypecode, 
    enr_claimcoverage.claimcoverage_typename, 

    enr_txclaimcoveragespecification.txclaimcoveragespecification_id, 
    enr_txclaimcoveragespecification.txclaimcoveragespecification_txtypecode, 
    enr_txclaimcoveragespecification.txclaimcoveragespecification_typename,
     greatest(coalesce(enr_lossoccurrence.meta_load_dts, enr_claim.meta_load_dts, enr_claimstatus.meta_load_dts, enr_claimcoverage.meta_load_dts, enr_txclaimcoveragespecification.meta_load_dts, enr_lossnotification.meta_load_dts), coalesce(enr_claim.meta_load_dts, enr_claimstatus.meta_load_dts, enr_claimcoverage.meta_load_dts, enr_txclaimcoveragespecification.meta_load_dts, enr_lossnotification.meta_load_dts, enr_lossoccurrence.meta_load_dts), coalesce(enr_claimstatus.meta_load_dts, enr_claimcoverage.meta_load_dts, enr_txclaimcoveragespecification.meta_load_dts, enr_lossnotification.meta_load_dts, enr_lossoccurrence.meta_load_dts, enr_claim.meta_load_dts), coalesce(enr_claimcoverage.meta_load_dts, enr_txclaimcoveragespecification.meta_load_dts, enr_lossnotification.meta_load_dts, enr_lossoccurrence.meta_load_dts, enr_claim.meta_load_dts, enr_claimstatus.meta_load_dts), coalesce(enr_txclaimcoveragespecification.meta_load_dts, enr_lossnotification.meta_load_dts, enr_lossoccurrence.meta_load_dts, enr_claim.meta_load_dts, enr_claimstatus.meta_load_dts, enr_claimcoverage.meta_load_dts), coalesce(enr_lossnotification.meta_load_dts, enr_lossoccurrence.meta_load_dts, enr_claim.meta_load_dts, enr_claimstatus.meta_load_dts, enr_claimcoverage.meta_load_dts, enr_txclaimcoveragespecification.meta_load_dts)) as meta_load_dts
    from enr_lossnotification
    inner join enr_lossoccurrence on
        enr_lossnotification.lossnotification_lossoccurrence_describedlossoccurrenceid = enr_lossoccurrence.lossoccurrence_id
    inner join enr_claim on
        enr_claim.claim_lossoccurrence_initiatinglossoccurrenceid = enr_lossoccurrence.lossoccurrence_id
    inner join enr_claimstatus on
        enr_claimstatus.claimstatus_claim_owningclaimid = enr_claim.claim_id
    left join enr_claimcoverage on
        enr_claim.claim_id = enr_claimcoverage.claimcoverage_claim_includingclaimid
    left join enr_txclaimcoveragespecification on
        enr_claimcoverage.claimcoverage_txclaimcoveragespecification_basedonid = enr_txclaimcoveragespecification.txclaimcoveragespecification_id
    
)

select * from final