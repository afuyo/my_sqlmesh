{{
  config(
    materialized = 'table',
    )
}}

with cc_claim as (
    select
    *
    from {{ ref('enr_gwno_cc_claim') }}

), cc_incident as (
    select
    *
    from {{ ref('enr_gwno_cc_incident') }}

), cc_exposure as (
    select
    *
    from {{ ref('enr_gwno_cc_exposure') }}

), cc_coverage as (
    select
    *
    from {{ ref('enr_gwno_cc_coverage') }}

), cc_policy as (
    select
    *
    from {{ ref('enr_gwno_cc_policy') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_incident.id incidentid,
    cc_exposure.id exposureid,
    cc_coverage.id coverageid,
    cc_policy.id policyid,
    cc_policy.objektnr_tco,
    cc_policy.productsequencenumber_tno,
    cc_policy.policynumber,
    cc_policy.stednr_tco,
    cc_policy.modulenr_tno,
    cc_policy.customertype_tco,
    cc_policy.productnumber_tco,
    cc_coverage.notes,
    cc_coverage.riskunitid,
    cc_coverage.policysystemid
    from 
    cc_claim
    inner join
    cc_incident
    on cc_claim.id = cc_incident.claimid 
    inner join 
    cc_exposure
    on cc_incident.id = cc_exposure.incidentid
    inner join
    cc_coverage
    on cc_exposure.coverageid = cc_coverage.id
    left join
    cc_policy
    on cc_coverage.policyid = cc_policy.id
  

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    incidentid,
    'GWNO.ExposureID:'||cast(exposureid as varchar) claimcoverage_id,
    objektnr_tco,
    productsequencenumber_tno,
    policynumber,
    stednr_tco,
    modulenr_tno,
    customertype_tco,
    productnumber_tco,
    policysystemid
    from
    combine
)

select * from final
