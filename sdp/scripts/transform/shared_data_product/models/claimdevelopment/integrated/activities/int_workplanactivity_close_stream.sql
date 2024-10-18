{{
  config(
    materialized = 'table',
    )
}}

with int_claimworkplan as (
    select
    *
    from {{ ref('int_claimworkplan') }}
    where claimactivity_completeddatetime is not null

), int_claimbase as (
    select
    *
    from {{ ref('int_claimbase') }}

), claimproduct as (
    select distinct
    claim_id,
    productspecification_productcode ,
    productspecification_name ,
    productgroupspecification_productcode ,
    productgroupspecification_name 
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO', 'GWDK')
    and productspecification_productcode is not null

), int_lossoccurrencecategories as (
    select
    *
    from {{ ref('int_lossoccurrencecategories') }}

), int_workplancategories as (
    select
    *
    from {{ ref('int_workplancategories') }}

), claimrole_createuser as (
    select
    *
    from {{ ref('int_claimrole_createuser') }}

), claimrole_assigneduser as (
    select
    *
    from {{ ref('int_claimrole_assigneduser') }}    

), claimrole_assignedgroup as (
    select
    *
    from {{ ref('int_claimrole_assignedgroup') }}

), claimworkplanactivity as (
    select
    *
    from {{ ref('int_claimrole_assignedgroup') }}

), claims_with_claimcoverages as (
    select
    claim_id,
    count(*) as number_of_claimcoverages
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO', 'GWDK')
    and claimcoverage_id is not null
    group by 1   

), preparations as (
    select 
    int_claimworkplan.claim_id,
    int_claimworkplan.claim_identifier,
    int_claimworkplan.claim_txmetasource,
    int_claimworkplan.claimactivity_claimcoverage_utilizingclaimbaseid,
    int_claimworkplan.claimactivity_claim_utilizingclaimbaseid,
    int_claimworkplan.claimactivity_id,
    {{ convert_string_to_timestamp('int_claimworkplan.claimactivity_completeddatetime') }} as claimactivity_completeddatetime,
    {{ convert_string_to_timestamp('int_claimworkplan.claimactivity_creationdatetime') }} as claimactivity_creationdatetime,
    int_claimworkplan.claimactivity_description,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivity_followupdatetime') }} as varchar) as claimactivity_followupdatetime,
    int_claimworkplan.claimactivity_name,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivity_plannedperiodstart') }} as varchar) as claimactivity_plannedperiodstart,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivity_txmetastarteventtime') }} as varchar) as claimactivity_txmetastarteventtime,
    int_claimworkplan.claimactivity_priority,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivity_requestdatetime') }} as varchar) as claimactivity_requestdatetime,
    int_claimworkplan.claimactivity_typename,
    int_claimworkplan.activitystatus_typename,
    int_claimworkplan.activitystatus_txtypecode,
    int_claimworkplan.category_name,
    int_claimworkplan.category_txtypecode,
    int_claimworkplan.claimactivitytemplate_id,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivitytemplate_creationdatetime') }} as varchar) as claimactivitytemplate_creationdatetime,
    int_claimworkplan.claimactivitytemplate_description,
    int_claimworkplan.claimactivitytemplate_name,
    cast({{ convert_string_to_timestamp('int_claimworkplan.claimactivitytemplate_txmetastarteventtime') }} as varchar) as claimactivitytemplate_txmetastarteventtime,
    int_claimworkplan.claimactivitytemplate_priority,
    int_claimworkplan.claimactivitytemplate_typename,
    int_claimworkplan.claimactivitytemplate_txtypecode,
    int_claimworkplan.claimactivitytemplate_category_name,
    int_claimworkplan.claimactivitytemplate_category_txtypecode,
    int_claimworkplan.goal_escalation_name,
    int_claimworkplan.goal_escalation_goal_targetqualification,
    int_claimworkplan.goal_escalation_quantity,
    int_claimworkplan.goal_target_name,
    int_claimworkplan.goal_target_goal_targetqualification,
    int_claimworkplan.goal_target_quantity,
    int_claimworkplan.claimworkplanactivityrole_createuser_username,
    int_claimworkplan.claimworkplanactivityrole_createuser_fullname,
    int_claimworkplan.claimworkplanactivityrole_closeuser_username,
    int_claimworkplan.claimworkplanactivityrole_closeuser_fullname,
    int_claimworkplan.claimworkplanactivityrole_updateuser_username,
    int_claimworkplan.claimworkplanactivityrole_updateuser_fullname,
    int_claimworkplan.claimworkplanactivityrole_assigneduser_username,
    int_claimworkplan.claimworkplanactivityrole_assigneduser_fullname,
    int_claimworkplan.claimworkplanactivityrole_assignedbyuser_username,
    int_claimworkplan.claimworkplanactivityrole_assignedbyuser_fullname,
    int_claimworkplan.claimworkplanactivityrole_assignedgroup_fullname,

    int_claimbase.lossnotification_id,
    int_claimbase.lossnotification_lossoccurrence_describedlossoccurrenceid,
    int_claimbase.lossnotification_method,
    cast({{ convert_string_to_timestamp('int_claimbase.lossnotification_receptiondatetime') }} as varchar) as lossnotification_receptiondatetime,
    cast({{ convert_string_to_timestamp('int_claimbase.lossoccurrence_datetime') }} as varchar) as lossoccurrence_datetime,
    int_claimbase.lossoccurrence_id,
    cast({{ convert_string_to_timestamp('int_claimbase.claim_creationdatetime') }} as varchar) as claim_creationdatetime,
    int_claimbase.claim_decisionreasondescription,
    cast({{ convert_string_to_timestamp('int_claimbase.claim_effectiveperiodend') }} as varchar) as claim_effectiveperiodend,
    cast({{ convert_string_to_timestamp('int_claimbase.claim_effectiveperiodstart') }} as varchar) as claim_effectiveperiodstart,

    int_claimbase.claim_lossoccurrence_initiatinglossoccurrenceid,
    int_claimbase.claim_source,
    int_claimbase.claim_txstplevel,
    int_claimbase.claim_txtypecode,
    int_claimbase.claim_typename,
    int_claimbase.claimstatus_claim_owningclaimid,
    int_claimbase.claimstatus_code,
    int_claimbase.claimstatus_id,
    int_claimbase.claimstatus_name,
    int_claimbase.claimstatus_txtypecode,
    int_claimbase.claimstatus_typename,

    claimproduct.productspecification_productcode,
    claimproduct.productspecification_name,
    claimproduct.productgroupspecification_productcode,
    claimproduct.productgroupspecification_name,
    
    claims_with_claimcoverages.number_of_claimcoverages,

    claimrole_createuser.assignedidentifier_identifier claimrole_createuser_username,
    claimrole_createuser.partyname_fullname claimrole_createuser_fullname,
    claimrole_assigneduser.assignedidentifier_identifier claimrole_assigneduser_username,
    claimrole_assigneduser.partyname_fullname claimrole_assigneduser_fullname,
    claimrole_assignedgroup.partyname_fullname claimrole_assignedgroup,

    int_workplancategories.category_json workplancategories_category_json,
    int_lossoccurrencecategories.category_json lossoccurrencecategories_category_json

    from int_claimworkplan
    left join 
    int_claimbase
    on int_claimworkplan.claim_id = int_claimbase.claim_id

    left join
    claimrole_createuser
    on int_claimworkplan.claim_id = claimrole_createuser.claim_id
    left join
    claimrole_assigneduser
    on int_claimworkplan.claim_id = claimrole_assigneduser.claim_id
    left join
    claimrole_assignedgroup
    on int_claimworkplan.claim_id = claimrole_assignedgroup.claim_id

    left join
    claimproduct
    on int_claimbase.claim_id = claimproduct.claim_id
    left join
    claims_with_claimcoverages
    on int_claimbase.claim_id = claims_with_claimcoverages.claim_id
    left join
    int_workplancategories
    on int_claimworkplan.claimactivity_id = int_workplancategories.claimactivity_id
    left join
    int_lossoccurrencecategories
    on int_claimbase.lossoccurrence_id = int_lossoccurrencecategories.lossoccurrence_id

), build_feature_json as (
    select
    claimactivity_id as activity_id,
    if(claimactivity_completeddatetime > claimactivity_creationdatetime, claimactivity_completeddatetime, date_add('millisecond', 1, claimactivity_creationdatetime)) ts,
    claim_identifier as claim_number,
    if(claim_txmetasource = 'GWNO', 'Avslutt workplan aktivitet', 'Afslut workplan aktivitet') as activity,
    claim_id as anonymous_claim_id,
    'Workplan' AS _source_eventtype,
    0 as revenue_impact,
    0 as activity_occurrence,
    if(claimactivity_completeddatetime > claimactivity_creationdatetime, claimactivity_completeddatetime, date_add('millisecond', 1, claimactivity_creationdatetime)) as activity_repeated_at,
        '{'||
            '"activity_impact_level":'||'"'|| if(claimactivity_claimcoverage_utilizingclaimbaseid is not null, 'Exposure', 'Claim') || '",' ||
            '"claim_source":'||'"'|| if(claim_txmetasource is not null, claim_txmetasource, '') || '",' ||
            '"claim_number_of_exposures":'||'"'|| if(number_of_claimcoverages is not null, cast(number_of_claimcoverages as varchar), '0') || '",' ||        
            '"line_of_business":'||'"'|| if(claim_typename is not null, claim_typename, '') || '",' ||
            '"claim_stplevel":'||'"'|| if(claim_txstplevel is not null, claim_txstplevel, '') || '",' ||
            '"lossdate":'||'"'|| if(lossoccurrence_datetime is not null, lossoccurrence_datetime, '') || '",' ||
            '"notificationdate":'||'"'|| if(lossnotification_receptiondatetime is not null, lossnotification_receptiondatetime, '') || '",' ||
            '"claim_closedate":'||'"'|| if(claim_effectiveperiodend is not null, claim_effectiveperiodend, '') || '",' ||                
            '"lossnotification_method":'||'"'|| if(lossnotification_method is not null, lossnotification_method, '') || '",' ||
            '"claim_closedoutcome":'||'"'|| if(claim_decisionreasondescription  is not null, claim_decisionreasondescription , '') || '",' ||
            '"claimstatus_typecode":'||'"'|| if(claimstatus_txtypecode   is not null, claimstatus_txtypecode  , '') || '",' ||
            '"claimstatus_name":'||'"'|| if(claimstatus_typename   is not null, claimstatus_typename  , '') || '",' ||
            '"claim_createuser_username":'||'"'|| if(claimrole_createuser_username is not null, claimrole_createuser_username, '') || '",' ||
            '"claim_createuser_fullname":'||'"'|| if(claimrole_createuser_fullname is not null, claimrole_createuser_fullname, '') || '",' ||
            '"claim_assigneduser_username":'||'"'|| if(claimrole_assigneduser_username is not null, claimrole_assigneduser_username, '') || '",' ||
            '"claim_assigneduser_fullname":'||'"'|| if(claimrole_assigneduser_fullname is not null, claimrole_assigneduser_fullname, '') || '",' ||
            '"claim_assigned_group":'||'"'|| if(claimrole_assignedgroup is not null, claimrole_assignedgroup, '') || '",' ||

            '"activity_createuser_username":'||'"'|| if(claimworkplanactivityrole_createuser_username is not null, claimworkplanactivityrole_createuser_username, '') || '",' ||
            '"activity_createuser_fullname":'||'"'|| if(claimworkplanactivityrole_createuser_fullname is not null, claimworkplanactivityrole_createuser_fullname, '') || '",' ||
            '"activity_closeuser_username":'||'"'|| if(claimworkplanactivityrole_closeuser_username is not null, claimworkplanactivityrole_closeuser_username, '') || '",' ||
            '"activity_closeuser_fullname":'||'"'|| if(claimworkplanactivityrole_closeuser_fullname is not null, claimworkplanactivityrole_closeuser_fullname, '') || '",' ||
            '"activity_updateuser_username":'||'"'|| if(claimworkplanactivityrole_updateuser_username is not null, claimworkplanactivityrole_updateuser_username, '') || '",' ||
            '"activity_updateuser_fullname":'||'"'|| if(claimworkplanactivityrole_updateuser_fullname is not null, claimworkplanactivityrole_updateuser_fullname, '') || '",' ||
            '"activity_assigneduser_username":'||'"'|| if(claimworkplanactivityrole_assigneduser_username is not null, claimworkplanactivityrole_assigneduser_username, '') || '",' ||
            '"activity_assigneduser_fullname":'||'"'|| if(claimworkplanactivityrole_assigneduser_fullname is not null, claimworkplanactivityrole_assigneduser_fullname, '') || '",' ||
            '"activity_assignedbyuser_username":'||'"'|| if(claimworkplanactivityrole_assignedbyuser_username is not null, claimworkplanactivityrole_assignedbyuser_username, '') || '",' ||
            '"activity_assignedbyuser_fullname":'||'"'|| if(claimworkplanactivityrole_assignedbyuser_fullname is not null, claimworkplanactivityrole_assignedbyuser_fullname, '') || '",' ||

            '"activity_assignedgroup":'||'"'|| if(claimworkplanactivityrole_assignedgroup_fullname is not null, claimworkplanactivityrole_assignedgroup_fullname, '') || '",' ||

            '"activity_performer_username":'||'"'|| if(claimworkplanactivityrole_closeuser_username is not null, claimworkplanactivityrole_closeuser_username, '') || '",' ||
            '"activity_performer_fullname":'||'"'|| if(claimworkplanactivityrole_closeuser_username is not null, claimworkplanactivityrole_closeuser_username, '') || '",' ||

            '"activity_escalationdate":'||'"'|| if(claimactivity_followupdatetime is not null, claimactivity_followupdatetime, '') || '",' ||
            '"activity_assignmentdate":'||'"'|| if(claimactivity_requestdatetime is not null, claimactivity_requestdatetime, '') || '",' ||
            '"activity_targetdate":'||'"'|| if(claimactivity_plannedperiodstart is not null, claimactivity_plannedperiodstart, '') || '",' ||
            '"activity_priority":'||'"'|| if(claimactivity_priority is not null, claimactivity_priority, '') || '",' ||
            '"activity_subject":'||'"'|| if(claimactivity_name is not null, claimactivity_name, '') || '",' ||
            '"activity_description":'||'"'|| if(claimactivity_description is not null, claimactivity_description, '') || '",' ||

            '"activitypattern_subject":'||'"'|| if(claimactivitytemplate_name is not null, claimactivitytemplate_name, '') || '",' ||
            '"activitypattern_targetdays":'||'"'|| if(goal_target_quantity is not null, cast(cast(goal_target_quantity as int) as varchar), '') || '",' ||
            '"activitypattern_escalationdays":'||'"'|| if(goal_escalation_quantity is not null, cast(cast(goal_escalation_quantity as int) as varchar), '') || '",' ||
            '"activitypattern_code":'||'"'|| if(claimactivitytemplate_txtypecode is not null, claimactivitytemplate_txtypecode, '') || '",' ||

            '"productcode":'||'"'|| if(productspecification_productcode is not null, productspecification_productcode, '') || '",' ||
            '"productname":'||'"'|| if(productspecification_name is not null, productspecification_name, '') || '",' ||
            '"productgroupcode":'||'"'|| if(productgroupspecification_productcode is not null, productgroupspecification_productcode, '') || '",' ||
            '"productgroupname":'||'"'|| if(productgroupspecification_name is not null, productgroupspecification_name, '') || '"' ||

            if(workplancategories_category_json is not null, ',', '') ||
            if(workplancategories_category_json is not null, workplancategories_category_json, '')  ||
            if(lossoccurrencecategories_category_json is not null, ',', '') ||
            if(lossoccurrencecategories_category_json is not null, lossoccurrencecategories_category_json, '')  
        ||'}' as feature_json
    from preparations

), final as (
    select * from build_feature_json
)

select * from final
