{{
  config(
    materialized = 'table',
    )
}}

with int_claimworkplan_obt as (
    select
    *
    from {{ ref('int_claimworkplan_obt') }}

), int_claimworkplan_template_obt as (
    select
    *
    from {{ ref('int_claimworkplan_template_obt') }}

), activitydependency as (
    select
    *
    from {{ ref('enr_activitydependency') }}
    where activitydependency_txmetasource in ('GWNO','GWDK')
    and activitydependency_txmetachange != 'Delete'

), claimworkplanactivityrole_assignedbyuser as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_assignedbyuser') }}

), claimworkplanactivityrole_assigneduser as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_assigneduser') }}

), claimworkplanactivityrole_closeuser as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_closeuser') }}

), claimworkplanactivityrole_createuser as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_createuser') }}

), claimworkplanactivityrole_updateuser as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_updateuser') }}

), claimworkplanactivityrole_assignedgroup as (
    select
    *
    from {{ ref('int_claimworkplanactivityrole_assignedgroup') }}


), final as (
    select
    int_claimworkplan_obt.*,
    int_claimworkplan_template_obt.*,

    claimworkplanactivityrole_createuser.assignedidentifier_identifier claimworkplanactivityrole_createuser_username,
    claimworkplanactivityrole_createuser.partyname_fullname claimworkplanactivityrole_createuser_fullname,

    claimworkplanactivityrole_closeuser.assignedidentifier_identifier claimworkplanactivityrole_closeuser_username,
    claimworkplanactivityrole_closeuser.partyname_fullname claimworkplanactivityrole_closeuser_fullname,

    claimworkplanactivityrole_updateuser.assignedidentifier_identifier claimworkplanactivityrole_updateuser_username,
    claimworkplanactivityrole_updateuser.partyname_fullname claimworkplanactivityrole_updateuser_fullname,
    
    claimworkplanactivityrole_assigneduser.assignedidentifier_identifier claimworkplanactivityrole_assigneduser_username,
    claimworkplanactivityrole_assigneduser.partyname_fullname claimworkplanactivityrole_assigneduser_fullname,

    claimworkplanactivityrole_assignedbyuser.assignedidentifier_identifier claimworkplanactivityrole_assignedbyuser_username,
    claimworkplanactivityrole_assignedbyuser.partyname_fullname claimworkplanactivityrole_assignedbyuser_fullname,

    claimworkplanactivityrole_assignedgroup.partyname_fullname claimworkplanactivityrole_assignedgroup_fullname

    from
    int_claimworkplan_obt

    left join
    claimworkplanactivityrole_createuser
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_createuser.claimactivity_id
    left join
    claimworkplanactivityrole_closeuser
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_closeuser.claimactivity_id
    left join
    claimworkplanactivityrole_updateuser
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_updateuser.claimactivity_id
    left join
    claimworkplanactivityrole_assigneduser
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_assigneduser.claimactivity_id
    left join
    claimworkplanactivityrole_assignedbyuser
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_assignedbyuser.claimactivity_id
    left join
    claimworkplanactivityrole_assignedgroup
    on int_claimworkplan_obt.claimactivity_id = claimworkplanactivityrole_assignedgroup.claimactivity_id
    left join
    activitydependency
    on int_claimworkplan_obt.claimactivity_id = activitydependency.activitydependency_claimactivity_fulfillingactivityid
    left join 
    int_claimworkplan_template_obt
    on activitydependency.activitydependency_claimactivity_dependentactivityid = int_claimworkplan_template_obt.claimactivitytemplate_id
)

select * from final
