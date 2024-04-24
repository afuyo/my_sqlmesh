{{
  config(
    materialized = 'table',
    )
}}

with claimactivitytemplate as (
    select
    *
    from {{ ref('enr_claimactivity') }}
    where claimactivity_txmetasource in ('GWNO','GWDK')
    and claimactivity_txmetachange != 'Delete'
    and claimactivity_typename = 'Workplan activity template'

), categorymembership as (
    select
    *
    from {{ ref('enr_categorymembership') }}
    where categorymembership_txmetasource in ('GWNO','GWDK')
    and categorymembership_txmetachange != 'Delete'
    and categorymembership_claimactivity_categorizedsubjectid like '%ContextActivityPattern%'

), category as (
    select
    *
    from {{ ref('enr_category') }}
    where category_txmetasource in ('GWNO','GWDK')
    and category_txmetachange != 'Delete'
    and category_typename = 'Activity Type'

), goal_escalation as (
    select
    *
    from {{ ref('enr_goal') }}
    where goal_txmetasource in ('GWNO','GWDK')
    and goal_txmetachange != 'Delete'
    and goal_claimactivity_owningactivityid like '%ContextActivityPattern%'
    and goal_name = 'Escalation days'

), goal_target as (
    select
    *
    from {{ ref('enr_goal') }}
    where goal_txmetasource in ('GWNO','GWDK')
    and goal_txmetachange != 'Delete'
    and goal_claimactivity_owningactivityid like '%ContextActivityPattern%'
    and goal_name = 'Target days'

), final as (
    select
    claimactivity_id claimactivitytemplate_id,
    claimactivity_creationdatetime claimactivitytemplate_creationdatetime,
    claimactivity_description claimactivitytemplate_description,
    claimactivity_name claimactivitytemplate_name,
    claimactivity_txmetastarteventtime claimactivitytemplate_txmetastarteventtime,
    claimactivity_priority claimactivitytemplate_priority,
    claimactivity_typename claimactivitytemplate_typename,
    claimactivity_txtypecode claimactivitytemplate_txtypecode,
    category_name claimactivitytemplate_category_name,
    category_txtypecode claimactivitytemplate_category_txtypecode,
    goal_escalation.goal_name goal_escalation_name,
    goal_escalation.goal_targetqualification goal_escalation_goal_targetqualification,
    goal_escalation.goal_quantity goal_escalation_quantity,
    goal_target.goal_name goal_target_name,
    goal_target.goal_targetqualification goal_target_goal_targetqualification,
    goal_target.goal_quantity goal_target_quantity
    from
    claimactivitytemplate
    left join
    categorymembership
    on claimactivitytemplate.claimactivity_id = categorymembership.categorymembership_claimactivity_categorizedsubjectid
    left join
    category
    on categorymembership.categorymembership_category_includingcategoryid = category.category_id
    left join
    goal_escalation
    on claimactivitytemplate.claimactivity_id = goal_escalation.goal_claimactivity_owningactivityid 
    left join
    goal_target
    on claimactivitytemplate.claimactivity_id = goal_target.goal_claimactivity_owningactivityid 
)

select * from final
