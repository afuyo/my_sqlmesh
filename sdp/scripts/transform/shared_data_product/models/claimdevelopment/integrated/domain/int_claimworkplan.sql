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

), final as (
    select
    int_claimworkplan_obt.*,
    int_claimworkplan_template_obt.*
    from
    int_claimworkplan_obt
    left join
    activitydependency
    on int_claimworkplan_obt.claimactivity_id = activitydependency.activitydependency_claimactivity_fulfillingactivityid
    left join 
    int_claimworkplan_template_obt
    on activitydependency.activitydependency_claimactivity_dependentactivityid = int_claimworkplan_template_obt.claimactivitytemplate_id

)

select * from final
