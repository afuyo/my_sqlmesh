{{
  config(
    materialized = 'table',
    )
}}

with int_claimgrouping as (
    select
    claimgrouping_id,
    claimgrouping_identifier,
    claimgrouping_name,
    substring(claimgrouping_name, length(claimgrouping_name)-7) as primaryclaimnumber, 
    claimgrouping_typename,
    claim_identifier,
    claim_id
    from {{ ref('int_claimgrouping') }}
    where claim_txmetasource = 'GWNO'
    and claimgrouping_typename = 'Pet Claims on Same Incident'

), combine as (
    select
    *,
    if(claim_identifier = primaryclaimnumber,true,false) primaryclaim
    from
    int_claimgrouping

), final as (
    select * from combine
)

select * from final
