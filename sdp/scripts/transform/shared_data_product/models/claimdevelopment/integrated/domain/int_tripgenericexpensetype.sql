{{
  config(
    materialized = 'table',
    )
}}

with claim as (
    select
    *
    from {{ ref('enr_gwdk_cc_claim') }}

), incident as (
    select
    *
    from {{ ref('enr_gwdk_cc_incident') }}

), exposure as (
    select
    *
    from {{ ref('enr_gwdk_cc_exposure') }}

), tripgenericexpense as (
    select
    *
    from {{ ref('enr_gwdk_ccx_tripgenericexpense_tco') }}

), tripgenericexpensetype as (
    select
    distinct
    id,
    typecode,
    l_da_dk
    from {{ ref('enr_gwdk_cctl_tripgenexptype_tco') }}


), combine as (
    select 
    claim.id, 
    claim.claimnumber, 
    incident.claimid claimid, 
    incident.id incidentid, 
    exposure.id exposureid, 
    tripgenericexpensetype.typecode tripgenericexpensetype_typecode, 
    tripgenericexpensetype.l_da_dk tripgenericexpensetype_name
    from 
    exposure
    left join
    incident
    on 
    exposure.incidentid = incident.id
    left join
    claim
    on
    incident.claimid = claim.id
    join
    tripgenericexpense
    on tripgenericexpense.tripincidentid = incident.id
    join 
    tripgenericexpensetype
    on
    tripgenericexpense.expensetype = tripgenericexpensetype.id

), final as (
    select 
    'GWDK.ExposureID:'||cast(exposureid as varchar) claimcoverage_id,
    listagg(distinct tripgenericexpensetype_name, '|') within group (order by tripgenericexpensetype_name) as tripgenexpensetypelist
    from
    combine
    group by 1

)

select * from final
