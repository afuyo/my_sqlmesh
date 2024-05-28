{{
  config(
    materialized = 'table',
    )
}}

with int_claimbase as (
    select
    claim_identifier as claim_number,
    claim_lossoccurrence_initiatinglossoccurrenceid as anonymous_claim_id,
    claim_id as activity_id,
    'Claim' AS _source_eventtype,
    'Skadeopprettelse' AS activity,
    {{ convert_string_to_timestamp('claim_creationdatetime') }} as ts,
    claim_source,
    claim_txstplevel,
    claim_typename,
    lossnotification_method,
    claimstatus_txtypecode,
    claimstatus_typename,
    claim_decisionreasondescription,
    cast({{ convert_string_to_timestamp('claim_effectiveperiodend') }} as varchar) as claim_effectiveperiodend,
    cast({{ convert_string_to_timestamp('lossnotification_receptiondatetime') }} as varchar) as lossnotification_receptiondatetime,
    cast({{ convert_string_to_timestamp('lossoccurrence_datetime') }} as varchar) as lossoccurrence_datetime,
    claim_id,
    claim_lossoccurrence_initiatinglossoccurrenceid
    from {{ ref('int_claimbase') }}
    where claim_source in ('GWNO','GWDK')

), claimproduct as (
    select distinct
    claim_id,
    productspecification_productcode ,
    productspecification_name ,
    productgroupspecification_productcode ,
    productgroupspecification_name 
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO','GWDK')
    and productspecification_productcode is not null

), int_lossoccurrencecategories as (
    select
    *
    from {{ ref('int_lossoccurrencecategories') }}

), claimrole_webfnolcreateuser as (
    select
    *
    from {{ ref('int_claimrole_webfnolcreateuser') }}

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

), int_hist_claimlevelamounts as (
    select
    *
    from {{ ref('int_hist_claimlevelamounts') }}

), claims_with_claimcoverages as (
    select
    claim_id,
    count(*) as number_of_claimcoverages
    from {{ ref('int_claimcoverage') }}
    where claim_source in ('GWNO','GWDK')
    and claimcoverage_id is not null
    group by 1

), prepare_stream_feature_json as (
    select 
    int_claimbase.claim_id activity_id,
    int_claimbase.ts,
    int_claimbase.claim_number,
    int_claimbase.activity,
    int_claimbase.anonymous_claim_id,
    int_claimbase._source_eventtype,
    coalesce(int_hist_claimlevelamounts.total_amount_balance, 0) as revenue_impact,
    0 as activity_occurrence,
    int_claimbase.ts as activity_repeated_at,
    '{'||
        '"activity_impact_level":'||'"'|| 'Claim' || '",' ||
        '"claim_source":'||'"'|| if(int_claimbase.claim_source is not null, int_claimbase.claim_source, '') || '",' ||
        '"claim_number_of_exposures":'||'"'|| if(claims_with_claimcoverages.number_of_claimcoverages is not null, cast(claims_with_claimcoverages.number_of_claimcoverages as varchar), '0') || '",' ||
        '"line_of_business":'||'"'|| if(int_claimbase.claim_typename is not null, int_claimbase.claim_typename, '') || '",' ||
        '"claim_stplevel":'||'"'|| if(int_claimbase.claim_txstplevel is not null, int_claimbase.claim_txstplevel, '') || '",' ||
        '"lossdate":'||'"'|| if(int_claimbase.lossoccurrence_datetime is not null, int_claimbase.lossoccurrence_datetime, '') || '",' ||
        '"notificationdate":'||'"'|| if(int_claimbase.lossnotification_receptiondatetime is not null, int_claimbase.lossnotification_receptiondatetime, '') || '",' ||
        '"claim_closedate":'||'"'|| if(int_claimbase.claim_effectiveperiodend is not null, int_claimbase.claim_effectiveperiodend, '') || '",' ||                
        '"lossnotification_method":'||'"'|| if(int_claimbase.lossnotification_method is not null, int_claimbase.lossnotification_method, '') || '",' ||
        '"claim_closedoutcome":'||'"'|| if(int_claimbase.claim_decisionreasondescription  is not null, int_claimbase.claim_decisionreasondescription , '') || '",' ||
        '"claimstatus_typecode":'||'"'|| if(int_claimbase.claimstatus_txtypecode   is not null, int_claimbase.claimstatus_txtypecode  , '') || '",' ||
        '"claimstatus_name":'||'"'|| if(int_claimbase.claimstatus_typename   is not null, int_claimbase.claimstatus_typename  , '') || '",' ||
        '"claim_csruser_username":'||'"'|| if(claimrole_webfnolcreateuser.assignedidentifier_identifier is not null, claimrole_webfnolcreateuser.assignedidentifier_identifier, '') || '",' ||
        '"claim_csruser_fullname":'||'"'|| if(claimrole_webfnolcreateuser.partyname_fullname is not null, claimrole_webfnolcreateuser.partyname_fullname, '') || '",' ||
        '"claim_createuser_username":'||'"'|| if(claimrole_createuser.assignedidentifier_identifier is not null, claimrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"claim_createuser_fullname":'||'"'|| if(claimrole_createuser.partyname_fullname is not null, claimrole_createuser.partyname_fullname, '') || '",' ||
        '"claim_assigneduser_username":'||'"'|| if(claimrole_assigneduser.assignedidentifier_identifier is not null, claimrole_assigneduser.assignedidentifier_identifier, '') || '",' ||
        '"claim_assigneduser_fullname":'||'"'|| if(claimrole_assigneduser.partyname_fullname is not null, claimrole_assigneduser.partyname_fullname, '') || '",' ||
        '"claim_assigned_group":'||'"'|| if(claimrole_assignedgroup.partyname_fullname is not null, claimrole_assignedgroup.partyname_fullname, '') || '",' ||
        '"activity_createuser_username":'||'"'|| if(claimrole_createuser.assignedidentifier_identifier is not null, claimrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_createuser_fullname":'||'"'|| if(claimrole_createuser.partyname_fullname is not null, claimrole_createuser.partyname_fullname, '') || '",' ||
        '"activity_performer_username":'||'"'|| if(claimrole_createuser.assignedidentifier_identifier is not null, claimrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_performer_fullname":'||'"'|| if(claimrole_createuser.partyname_fullname is not null, claimrole_createuser.partyname_fullname, '') || '",' ||
        '"productcode":'||'"'|| if(claimproduct.productspecification_productcode is not null, claimproduct.productspecification_productcode, '') || '",' ||
        '"productname":'||'"'|| if(claimproduct.productspecification_name is not null, claimproduct.productspecification_name, '') || '",' ||
        '"productgroupcode":'||'"'|| if(claimproduct.productgroupspecification_productcode is not null, claimproduct.productgroupspecification_productcode, '') || '",' ||
        '"productgroupname":'||'"'|| if(claimproduct.productgroupspecification_name is not null, claimproduct.productgroupspecification_name, '') || '"' ||
        if(int_lossoccurrencecategories.category_json is not null, ',', '') ||
        if(int_lossoccurrencecategories.category_json is not null, int_lossoccurrencecategories.category_json, '')
    ||'}' as feature_json
    from
    int_claimbase
    left join
    int_lossoccurrencecategories
    on int_claimbase.claim_lossoccurrence_initiatinglossoccurrenceid = int_lossoccurrencecategories.lossoccurrence_id
    left join
    claimrole_webfnolcreateuser
    on int_claimbase.claim_id = claimrole_webfnolcreateuser.claim_id    
    left join
    claimrole_createuser
    on int_claimbase.claim_id = claimrole_createuser.claim_id
    left join
    claimrole_assigneduser
    on int_claimbase.claim_id = claimrole_assigneduser.claim_id
    left join
    claimproduct
    on int_claimbase.claim_id = claimproduct.claim_id
    left join
    claims_with_claimcoverages
    on int_claimbase.claim_id = claims_with_claimcoverages.claim_id
    left join
    claimrole_assignedgroup
    on int_claimbase.claim_id = claimrole_assignedgroup.claim_id
    left join
    int_hist_claimlevelamounts
    on int_claimbase.claim_id = int_hist_claimlevelamounts.txclaimprovisionsummary_claim_includingclaimid
    and int_claimbase.ts >= int_hist_claimlevelamounts.meta_valid_from_dts
    and int_claimbase.ts < coalesce(int_hist_claimlevelamounts.meta_valid_to_dts, TIMESTAMP '9999-12-31 00:00:00.000')


), final as (
    select * from prepare_stream_feature_json
)

select * from final
