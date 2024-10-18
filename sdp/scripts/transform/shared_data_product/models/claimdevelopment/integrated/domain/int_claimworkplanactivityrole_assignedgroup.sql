{{
  config(
    materialized = 'table',
    )
}}

with gwdk_cc_activity as (
    select
    id, 
    'GWDK.GroupID:'||cast(assignedgroupid as varchar) partyname_id
    from {{ ref('enr_gwdk_cc_activity') }}

), enr_partyname as (
    select 
    partyname_id,
    partyname_fullname
    from {{ ref('enr_partyname') }}
    where
    partyname_id like 'GWDK.GroupID:%' 
    and txmetasource = 'GWDK'


), final as (
    select
    'GWDK.ID|GwdkContextActivity:'||cast(gwdk_cc_activity.id as varchar) claimactivity_id,
    'Group' as partyroleinactivity_typename,
    'Organization' as party_partykind,
    enr_partyname.partyname_fullname
    from
    gwdk_cc_activity
    inner join
    enr_partyname
    on gwdk_cc_activity.partyname_id = enr_partyname.partyname_id
)

select * from final
