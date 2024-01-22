{{
  config(
    materialized = 'table',
    )
}}

with claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('PMS','GWNO')
    and claim_txmetachange != 'Delete'

), claimstatus as (
    select
    *
    from {{ ref('enr_claimstatus') }}
    where claimstatus_txmetasource in ('PMS','GWNO')
    and claimstatus_txmetachange != 'Delete'

), lossoccurrence as (
    select
    *
    from {{ ref('enr_lossoccurrence') }}
    where lossoccurrence_txmetasource in ('PMS','GWNO')
    and lossoccurrence_txmetachange != 'Delete'

), lossnotification as (
    select
    *
    from {{ ref('enr_lossnotification') }}
    where lossnotification_txmetasource in ('PMS','GWNO')
    and lossnotification_txmetachange != 'Delete'

), claimcoverage as (
    select
    *
    from {{ ref('enr_claimcoverage') }}
    where claimcoverage_txmetasource in ('PMS','GWNO')
    and claimcoverage_txmetachange != 'Delete'

), txclaimcoveragespecification as (
    select
    *
    from {{ ref('enr_txclaimcoveragespecification') }}
    where txclaimcoveragespecification_txmetasource in ('PMS','GWNO')
    and txclaimcoveragespecification_txmetachange != 'Delete'

), final as (
    select
    lossnotification_id,
    lossnotification_method,
    lossnotification_receptiondatetime,
    lossnotification_txmetasource,
    lossoccurrence_datetime,
    lossoccurrence_id,
    lossoccurrence_txmetasource,
    claim_decisionreasondescription,
    claim_effectiveperiodend,
    claim_effectiveperiodstart,
    claim_id,
    claim_identifier,
    claim_txmetasource,
    claim_txstplevel,
    claim_txtypecode,
    claim_typename,
    claimstatus_code,
    claimstatus_name,
    claimstatus_txtypecode,
    claimstatus_typename,
    claimcoverage_coverage_authorizingagreementcomponentid,
    claimcoverage_effectiveperiodend,
    claimcoverage_id,
    claimcoverage_identifier,
    claimcoverage_txtypecode,
    claimcoverage_typename,
    txclaimcoveragespecification_txtypecode,
    txclaimcoveragespecification_typename
    from
    lossnotification
    inner join
    lossoccurrence
    on lossnotification.lossnotification_lossoccurrence_describedlossoccurrenceid = lossoccurrence.lossoccurrence_id
    inner join
    claim
    on claim.claim_lossoccurrence_initiatinglossoccurrenceid = lossoccurrence.lossoccurrence_id
    inner join
    claimstatus
    on claimstatus.claimstatus_claim_owningclaimid = claim.claim_id
    left join
    claimcoverage
    on claimcoverage.claimcoverage_claim_includingclaimid = claim.claim_id
    left join
    txclaimcoveragespecification
    on claimcoverage.claimcoverage_txclaimcoveragespecification_basedonid = txclaimcoveragespecification.txclaimcoveragespecification_id

)

select * from final
