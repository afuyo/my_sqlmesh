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
    --rank() over(partition by claim_identifier, lossadjustmentcaseassessment_activityperiodstartlocal  order by lossadjustmentcaseassessment_activityperiodstartlocal , lossadjustmentcaseassessment_id asc) as seq,
    --date_add('millisecond', rank() over(partition by claim_identifier, lossadjustmentcaseassessment_activityperiodstartlocal  order by lossadjustmentcaseassessment_activityperiodstartlocal , lossadjustmentcaseassessment_id asc)-1, lossadjustmentcaseassessment_activityperiodstartlocal) as ts
    claim_source,
    claim_txstplevel,
    claim_typename,
    claim_id,
    lossadjustmentcaseassessment_claimcoverage_utilizingclaimbaseid,
    lossadjustmentcaseassessment_document_utilizeddocumentid,
    lossadjustmentcaseassessment_claim_utilizingclaimbaseid,
    claim_lossoccurrence_initiatinglossoccurrenceid
    from {{ ref('int_lossadjustmentcaseassessment') }}


), claimproduct as (
    select distinct
    claim_id,
    productspecification_productcode ,
    productspecification_name ,
    productgroupspecification_productcode ,
    productgroupspecification_name 
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO', 'GWDK')
    and productgroupspecification_productcode is not null

), int_lossoccurrencecategories as (
    select
    *
    from {{ ref('int_lossoccurrencecategories') }}

), int_documentcategories as (
    select
    *
    from {{ ref('int_documentcategories') }}

), user as (
    select
    *
    from {{ ref('int_lossadjustmentcaseassessmentrole_user') }}

), prepare_stream_feature_json as (
    select 
    int_lossadjustmentcaseassessment.activity_id,
    int_lossadjustmentcaseassessment.ts,
    int_lossadjustmentcaseassessment.claim_number,
    int_lossadjustmentcaseassessment.activity,
    int_lossadjustmentcaseassessment.anonymous_claim_id,
    int_lossadjustmentcaseassessment._source_eventtype,
    '{'||
        '"activity_impact_level":'||'"'|| if(int_lossadjustmentcaseassessment.lossadjustmentcaseassessment_claimcoverage_utilizingclaimbaseid is not null, 'Exposure', 'Claim') || '",' ||
        '"productname":'||'"'|| if(claimproduct.productspecification_name is not null, claimproduct.productspecification_name, '') || '",' ||
        '"claim_source":'||'"'|| int_lossadjustmentcaseassessment.claim_source || '",' ||
        '"line_of_business":'||'"'|| int_lossadjustmentcaseassessment.claim_typename || '",' ||
        '"claim_stplevel":'||'"'|| int_lossadjustmentcaseassessment.claim_txstplevel || '",' ||
        '"activity_user_memoid":'||'"'|| if(user.assignedidentifier_identifier is not null, user.assignedidentifier_identifier, '') || '",' ||
        '"activity_user_fullname":'||'"'|| if(user.partyname_fullname is not null, user.partyname_fullname, '') || '",' ||
        '"productcode":'||'"'|| if(claimproduct.productspecification_productcode is not null, claimproduct.productspecification_productcode, '') || '",' ||
        '"productname":'||'"'|| if(claimproduct.productspecification_name is not null, claimproduct.productspecification_name, '') || '",' ||
        '"productgroupcode":'||'"'|| if(claimproduct.productgroupspecification_productcode is not null, claimproduct.productgroupspecification_productcode, '') || '",' ||
        '"productgroupname":'||'"'|| if(claimproduct.productgroupspecification_name is not null, claimproduct.productgroupspecification_name, '') || '"' ||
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
    user
    on int_lossadjustmentcaseassessment.activity_id = user.lossadjustmentcaseassessment_id
    left join
    claimproduct
    on int_lossadjustmentcaseassessment.claim_id = claimproduct.claim_id

), final as (
    select * from prepare_stream_feature_json
)

select * from final
