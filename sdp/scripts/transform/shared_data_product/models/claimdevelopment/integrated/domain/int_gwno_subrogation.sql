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

), cc_subrogation as (
    select
    *,
    'GWNO.ContactID:'||cast(adverseparty_tco as varchar) partyname_id
    from {{ ref('enr_gwno_cc_subrogation') }}

), enr_partyname as (
    select
    *
    from {{ ref('enr_partyname') }}
    where txmetasource = 'GWNO'

), cctl_subrogationtype_tco as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_subrogationtype_tco') }}

), combine as (
    select 
    cc_claim.id claimid, 
    cc_incident.id incidentid,
    cc_exposure.id exposureid,
    cc_subrogation.id subrogationid,
    enr_partyname.fullname adverseparty_tco_name,
    cctl_subrogationtype_tco.typecode subrogation_typecode, 
    cctl_subrogationtype_tco.l_nb_no subrogation_name
    from 
    cc_claim
    inner join
    cc_incident
    on cc_claim.id = cc_incident.claimid 
    inner join 
    cc_exposure
    on cc_incident.id = cc_exposure.incidentid
    inner join
    cc_subrogation
    on cc_exposure.id = cc_subrogation.exposureid
    left join
    cctl_subrogationtype_tco
    on cc_subrogation.subrogationtype_tco = cctl_subrogationtype_tco.id
    left join
    enr_partyname
    on cc_subrogation.partyname_id = enr_partyname.partyname_id
   

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    incidentid,
    'GWNO.ExposureID:'||cast(exposureid as varchar) claimcoverage_id,
    subrogationid,
    adverseparty_tco_name,
    subrogation_typecode,
    subrogation_name
    from
    combine
)

select * from final
