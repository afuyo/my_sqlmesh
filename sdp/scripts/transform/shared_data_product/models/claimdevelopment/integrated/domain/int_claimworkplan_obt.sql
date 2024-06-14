{{
  config(
    materialized = 'table',
    )
}}

with claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('GWNO','GWDK')
    and claim_txmetachange != 'Delete'

), claimcoverage as (
    select
    *
    from {{ ref('enr_claimcoverage') }}
    where claimcoverage_txmetasource in ('GWNO','GWDK')
    and claimcoverage_txmetasource != 'Delete'

), claimactivity as (
    select
    *
    from {{ ref('enr_claimactivity') }}
    where claimactivity_txmetasource in ('GWNO','GWDK')
    and claimactivity_txmetachange != 'Delete'
    and claimactivity_typename = 'Workplan activity'

), claimactivity_status as (
    select
    *
    from {{ ref('enr_activitystatus') }}
    where activitystatus_txmetasource in ('GWNO','GWDK')
    and activitystatus_txmetachange != 'Delete'
    and activitystatus_claimactivity_owningactivityid like '%ContextActivity%'

), categorymembership as (
    select
    *
    from {{ ref('enr_categorymembership') }}
    where categorymembership_txmetasource in ('GWNO','GWDK')
    and categorymembership_txmetachange != 'Delete'
    and categorymembership_claimactivity_categorizedsubjectid like '%ContextActivity%'

), category as (
    select
    *
    from {{ ref('enr_category') }}
    where category_txmetasource in ('GWNO','GWDK')
    and category_txmetachange != 'Delete'
    and category_typename = 'Activity Type'

), claim_workplan_activities as (
    select
    claim_id,
    claim_identifier,
    claim_txmetasource,
    claimactivity_claimcoverage_utilizingclaimbaseid,
    claimactivity_claim_utilizingclaimbaseid,
    claimactivity_id,
    claimactivity_completeddatetime,
    claimactivity_creationdatetime,
    claimactivity_description,
    claimactivity_followupdatetime,
    claimactivity_name,
    claimactivity_plannedperiodstart,
    claimactivity_txmetastarteventtime,
    claimactivity_priority,
    claimactivity_requestdatetime,
    claimactivity_typename,
    activitystatus_typename,
    activitystatus_txtypecode,
    category_name,
    category_txtypecode
    from
    claim
    inner join
    claimactivity
    on claim.claim_id = claimactivity.claimactivity_claim_utilizingclaimbaseid
        and claimactivity.claimactivity_claimcoverage_utilizingclaimbaseid is null
    left join
    claimactivity_status
    on claimactivity.claimactivity_id = claimactivity_status.activitystatus_claimactivity_owningactivityid
    left join
    categorymembership
    on claimactivity.claimactivity_id = categorymembership.categorymembership_claimactivity_categorizedsubjectid
    left join
    category
    on categorymembership.categorymembership_category_includingcategoryid = category.category_id

), claimcoverage_workplan_activities as (
    select
    claim_id,
    claim_identifier,
    claim_txmetasource,
    claimactivity_claimcoverage_utilizingclaimbaseid,
    claimactivity_claim_utilizingclaimbaseid,
    claimactivity_id,
    claimactivity_completeddatetime,
    claimactivity_creationdatetime,
    claimactivity_description,
    claimactivity_followupdatetime,
    claimactivity_name,
    claimactivity_plannedperiodstart,
    claimactivity_txmetastarteventtime,
    claimactivity_priority,
    claimactivity_requestdatetime,
    claimactivity_typename,
    activitystatus_typename,
    activitystatus_txtypecode,
    category_name,
    category_txtypecode
    from
    claim
    inner join
    claimcoverage
    on claim.claim_id = claimcoverage.claimcoverage_claim_includingclaimid
    inner join
    claimactivity
    on claimcoverage.claimcoverage_id = claimactivity.claimactivity_claimcoverage_utilizingclaimbaseid
        and claimactivity.claimactivity_claim_utilizingclaimbaseid is null
    left join
    claimactivity_status
    on claimactivity.claimactivity_id = claimactivity_status.activitystatus_claimactivity_owningactivityid
    left join
    categorymembership
    on claimactivity.claimactivity_id = categorymembership.categorymembership_claimactivity_categorizedsubjectid
    left join
    category
    on categorymembership.categorymembership_category_includingcategoryid = category.category_id

), final as (
    select * from claim_workplan_activities
    union all
    select * from claimcoverage_workplan_activities
)

select * from final
