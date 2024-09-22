{{
  config(
    materialized = 'table',
    )
}}

with int_lossadjustmentcaseassessment as (
    select
    claim_identifier as claim_number,
    claim_lossoccurrence_initiatinglossoccurrenceid as anonymous_claim_id,
    lossadjustmentcaseassessment_id as activity_id,
    SUBSTR(lossadjustmentcaseassessment_id, position('Context' in lossadjustmentcaseassessment_id)+7, position(':' in lossadjustmentcaseassessment_id) - (position('Context' in lossadjustmentcaseassessment_id)+7)) AS _source_eventtype,
    case lossadjustmentcaseassessment_typename
        when 'Egendefinert' then lossadjustmentcaseassessment_txcustomtypename
        else lossadjustmentcaseassessment_typename
        end as activity,
    {{ convert_string_to_timestamp('lossadjustmentcaseassessment_activityperiodstart') }} as ts,
    claim_source,
    claim_txstplevel,
    claim_typename,
    lossnotification_method,
    lossadjustmentcaseassessment_txsubrogationtype,
    claimstatus_txtypecode,
    claimstatus_typename,
    claim_decisionreasondescription,
    cast({{ convert_string_to_timestamp('claim_effectiveperiodend') }} as varchar) as claim_effectiveperiodend,
    cast({{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as varchar) as lossnotification_receptiondatetime,
    cast({{ convert_string_to_timestamp('lossoccurrence_datetime') }} as varchar) as lossoccurrence_datetime,
    claim_id,
    lossadjustmentcaseassessment_claimcoverage_utilizingclaimbaseid,
    lossadjustmentcaseassessment_document_utilizeddocumentid,
    lossadjustmentcaseassessment_claim_utilizingclaimbaseid,
    claim_lossoccurrence_initiatinglossoccurrenceid
    from {{ ref('int_lossadjustmentcaseassessment_obt') }}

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

), int_documentcategories as (
    select
    *
    from {{ ref('int_documentcategories') }}

), lossadjustmentcaseassessmentrole_createuser as (
    select
    *
    from {{ ref('int_lossadjustmentcaseassessmentrole_createuser') }}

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

), claims_with_claimcoverages as (
    select
    claim_id,
    count(*) as number_of_claimcoverages
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO','GWDK')
    and claimcoverage_id is not null
    group by 1    

), claim_raw_stplevel as (
    select
    *
    from  {{ ref('int_gwno_hist_claim_raw_stplevel') }}

), cc_history_raw_attributes as (
    select
    activity_id,
    description
    from  {{ ref('int_gwno_cc_history_raw_attributes') }}


), prepare_stream_feature_json as (
    select 
    int_lossadjustmentcaseassessment.activity_id,
    int_lossadjustmentcaseassessment.ts,
    int_lossadjustmentcaseassessment.claim_number,
    int_lossadjustmentcaseassessment.activity,
    int_lossadjustmentcaseassessment.anonymous_claim_id,
    int_lossadjustmentcaseassessment._source_eventtype,
    0 as revenue_impact,
    0 as activity_occurrence,
    int_lossadjustmentcaseassessment.ts as activity_repeated_at,
    '{'||
        '"activity_impact_level":'||'"'|| 
                if(
                    int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_claimcoverage_utilizingclaimbaseid is not null, 'Exposure', 
                    (
                        if(int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_txsubrogationtype is not null, 'Subrogation', 'Claim')
                    )
                ) 
                || '",' ||
        '"claim_source":'||'"'|| if(int_lossadjustmentcaseassessment.claim_source is not null, int_lossadjustmentcaseassessment.claim_source, '') || '",' ||
        '"claim_number_of_exposures":'||'"'|| if(claims_with_claimcoverages.number_of_claimcoverages is not null, cast(claims_with_claimcoverages.number_of_claimcoverages as varchar), '0') || '",' ||        
        '"line_of_business":'||'"'|| if(int_lossadjustmentcaseassessment.claim_typename is not null, int_lossadjustmentcaseassessment.claim_typename, '') || '",' ||
        '"claim_stplevel":'||'"'|| if(int_lossadjustmentcaseassessment.claim_txstplevel is not null, int_lossadjustmentcaseassessment.claim_txstplevel, '') || '",' ||
        '"claim_hist_stplevel":'||'"'|| if(int_gwno_hist_claim_raw_stplevel.l_nb_no is not null, int_gwno_hist_claim_raw_stplevel.l_nb_no, '') || '",' ||
        '"activity_description":'||'"'|| if(cc_history_raw_attributes.description is not null, cc_history_raw_attributes.description, '') || '",' ||
        '"lossdate":'||'"'|| if(int_lossadjustmentcaseassessment.lossoccurrence_datetime is not null, int_lossadjustmentcaseassessment.lossoccurrence_datetime, '') || '",' ||
        '"notificationdate":'||'"'|| if(int_lossadjustmentcaseassessment.lossnotification_receptiondatetime is not null, int_lossadjustmentcaseassessment.lossnotification_receptiondatetime, '') || '",' ||
        '"claim_closedate":'||'"'|| if(int_lossadjustmentcaseassessment.claim_effectiveperiodend is not null, int_lossadjustmentcaseassessment.claim_effectiveperiodend, '') || '",' ||        
        '"lossnotification_method":'||'"'|| if(int_lossadjustmentcaseassessment.lossnotification_method is not null, int_lossadjustmentcaseassessment.lossnotification_method, '') || '",' ||
        '"claim_closedoutcome":'||'"'|| if(int_lossadjustmentcaseassessment.claim_decisionreasondescription  is not null, int_lossadjustmentcaseassessment.claim_decisionreasondescription , '') || '",' ||
        '"claimstatus_typecode":'||'"'|| if(int_lossadjustmentcaseassessment.claimstatus_txtypecode   is not null, int_lossadjustmentcaseassessment.claimstatus_txtypecode  , '') || '",' ||
        '"claimstatus_name":'||'"'|| if(int_lossadjustmentcaseassessment.claimstatus_typename   is not null, int_lossadjustmentcaseassessment.claimstatus_typename  , '') || '",' ||
        '"claim_createuser_username":'||'"'|| if(claimrole_createuser.assignedidentifier_identifier is not null, claimrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"claim_createuser_fullname":'||'"'|| if(claimrole_createuser.partyname_fullname is not null, claimrole_createuser.partyname_fullname, '') || '",' ||
        '"claim_assigneduser_username":'||'"'|| if(claimrole_assigneduser.assignedidentifier_identifier is not null, claimrole_assigneduser.assignedidentifier_identifier, '') || '",' ||
        '"claim_assigneduser_fullname":'||'"'|| if(claimrole_assigneduser.partyname_fullname is not null, claimrole_assigneduser.partyname_fullname, '') || '",' ||
        '"claim_assigned_group":'||'"'|| if(claimrole_assignedgroup.partyname_fullname is not null, claimrole_assignedgroup.partyname_fullname, '') || '",' ||
        '"activity_createuser_username":'||'"'|| if(lossadjustmentcaseassessmentrole_createuser.assignedidentifier_identifier is not null, lossadjustmentcaseassessmentrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_createuser_fullname":'||'"'|| if(lossadjustmentcaseassessmentrole_createuser.partyname_fullname is not null, lossadjustmentcaseassessmentrole_createuser.partyname_fullname, '') || '",' ||
        '"activity_performer_username":'||'"'|| if(lossadjustmentcaseassessmentrole_createuser.assignedidentifier_identifier is not null, lossadjustmentcaseassessmentrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_performer_fullname":'||'"'|| if(lossadjustmentcaseassessmentrole_createuser.partyname_fullname is not null, lossadjustmentcaseassessmentrole_createuser.partyname_fullname, '') || '",' ||
        '"productcode":'||'"'|| if(claimproduct.productspecification_productcode is not null, claimproduct.productspecification_productcode, '') || '",' ||
        '"productname":'||'"'|| if(claimproduct.productspecification_name is not null, claimproduct.productspecification_name, '') || '",' ||
        '"productgroupcode":'||'"'|| if(claimproduct.productgroupspecification_productcode is not null, claimproduct.productgroupspecification_productcode, '') || '",' ||
        '"productgroupname":'||'"'|| if(claimproduct.productgroupspecification_name is not null, claimproduct.productgroupspecification_name, '') || '",' ||
        '"subrogationname":'||'"'|| if(int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_txsubrogationtype is not null, int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_txsubrogationtype, '') || '"' ||
        if(int_lossoccurrencecategories.category_json is not null, ',', '') ||
        if(int_lossoccurrencecategories.category_json is not null, int_lossoccurrencecategories.category_json, '') || 
        if(int_documentcategories.category_json is not null, ',', '') ||
        if(int_documentcategories.category_json is not null, int_documentcategories.category_json, '')
    ||'}' as feature_json
    from
    int_lossadjustmentcaseassessment
    left join
    int_lossoccurrencecategories
    on int_lossadjustmentcaseassessment.claim_lossoccurrence_initiatinglossoccurrenceid = int_lossoccurrencecategories.lossoccurrence_id
    left join
    int_documentcategories
    on int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_document_utilizeddocumentid = int_documentcategories.document_id
    left join
    lossadjustmentcaseassessmentrole_createuser
    on int_lossadjustmentcaseassessment.activity_id = lossadjustmentcaseassessmentrole_createuser.lossadjustmentcaseassessment_id
    left join
    claimrole_createuser
    on int_lossadjustmentcaseassessment.claim_id = claimrole_createuser.claim_id
    left join
    claimrole_assigneduser
    on int_lossadjustmentcaseassessment.claim_id = claimrole_assigneduser.claim_id
    left join
    claimproduct
    on int_lossadjustmentcaseassessment.claim_id = claimproduct.claim_id
    left join
    claims_with_claimcoverages
    on int_lossadjustmentcaseassessment.claim_id = claims_with_claimcoverages.claim_id
    left join
    claimrole_assignedgroup
    on int_lossadjustmentcaseassessment.claim_id = claimrole_assignedgroup.claim_id
    left join
    int_gwno_hist_claim_raw_stplevel
    on int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_claim_utilizingclaimbaseid = int_gwno_hist_claim_raw_stplevel.claim_id
    and int_lossadjustmentcaseassessment.ts >= int_gwno_hist_claim_raw_stplevel.meta_valid_from_dts
    and int_lossadjustmentcaseassessment.ts < int_gwno_hist_claim_raw_stplevel.meta_valid_to_dts
    left join
    cc_history_raw_attributes
    on int_lossadjustmentcaseassessment.activity_id = cc_history_raw_attributes.activity_id

), final as (
    select * from prepare_stream_feature_json
)

select * from final
