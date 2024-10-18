{{
  config(
    materialized = 'table',
    )
}}

with claim as (
    select
    *
    from {{ ref('enr_gwno_cc_claim') }}

), incident as (
    select
    *
    from {{ ref('enr_gwno_cc_incident') }}

), injurytype as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_injurytype') }}

), detailedinjurytype as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_detailedinjurytype') }}

), severitytype as (
    select
    distinct
    id,
    typecode,
    l_nb_no
    from {{ ref('enr_gwno_cctl_severitytype') }}

), combine as (
    select 
    claim.id, 
    claim.claimnumber, 
    incident.claimid claimid, 
    incident.id incidentid, 
    injurytype.typecode injurytype_typecode, 
    injurytype.l_nb_no injurytype_name,
    detailedinjurytype.typecode detailedinjurytype_typecode, 
    detailedinjurytype.l_nb_no detailedinjurytype_name,
    severitytype.typecode severitytype_typecode, 
    severitytype.l_nb_no severitytype_name
    from 
    incident
    inner join
    claim
    on incident.claimid = claim.id
    left join
    injurytype
    on incident.generalinjurytype = injurytype.id
    left join
    detailedinjurytype
    on incident.detailedinjurytype = detailedinjurytype.id
    left join
    severitytype
    on incident.severity = severitytype.id

), final as (
    select 
    'GWNO.ClaimID:'||cast(claimid as varchar) claim_id,
    incidentid,
    injurytype_typecode, 
    injurytype_name,
    detailedinjurytype_typecode, 
    detailedinjurytype_name,
    severitytype_typecode, 
    severitytype_name
    from
    combine
)

select * from final
