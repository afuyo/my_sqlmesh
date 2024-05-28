{{
  config(
    materialized = 'table',
    )
}}

with int_txclaimprovisiontransaction as (
    select
    claim_identifier as claim_number,
    claim_lossoccurrence_initiatinglossoccurrenceid as anonymous_claim_id,
    txclaimprovisiontransaction_id as activity_id,
    'TransactionLineItem' AS _source_eventtype,
    txclaimprovisiontransaction_typename as activity,
    {{ convert_string_to_timestamp('txclaimprovisiontransaction_creationdatetime') }} as ts,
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
    txclaimprovisiontransaction_txcosttypecode,
    txclaimprovisiontransaction_txcosttypename,
    txclaimprovisiontransaction_txpaymenttypecode,
    txclaimprovisiontransaction_txpaymenttypename,
    claim_id,
    txclaimprovisiontransaction_claimcoverage_comprisedclaimcomponentid,
    txclaimprovisiontransaction_claim_includingclaimid,
    claim_lossoccurrence_initiatinglossoccurrenceid
    from {{ ref('int_txclaimprovisiontransaction_obt') }}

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

), int_txclaimprovisiontransactioncategories as (
    select
    *
    from {{ ref('int_txclaimprovisiontransactioncategories') }}

), txclaimprovisiontransactionrole_createuser as (
    select
    *
    from {{ ref('int_txclaimprovisiontransactionrole_createuser') }}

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
    where claim_source in ('GWNO', 'GWDK')
    and claimcoverage_id is not null
    group by 1   

), prepare_stream_feature_json as (
    select 
    int_txclaimprovisiontransaction.activity_id,
    int_txclaimprovisiontransaction.ts,
    int_txclaimprovisiontransaction.claim_number,
    int_txclaimprovisiontransaction.activity,
    int_txclaimprovisiontransaction.anonymous_claim_id,
    int_txclaimprovisiontransaction._source_eventtype,
    coalesce(int_hist_claimlevelamounts.total_amount_balance, 0) as revenue_impact,
    0 as activity_occurrence,
    int_txclaimprovisiontransaction.ts as activity_repeated_at,
    '{'||
        '"activity_impact_level":'||'"'|| if(int_txclaimprovisiontransaction.txclaimprovisiontransaction_claimcoverage_comprisedclaimcomponentid is not null, 'Exposure', 'Claim') || '",' ||
        '"claim_source":'||'"'|| if(int_txclaimprovisiontransaction.claim_source is not null, int_txclaimprovisiontransaction.claim_source, '') || '",' ||
        '"claim_number_of_exposures":'||'"'|| if(claims_with_claimcoverages.number_of_claimcoverages is not null, cast(claims_with_claimcoverages.number_of_claimcoverages as varchar), '0') || '",' ||        
        '"line_of_business":'||'"'|| if(int_txclaimprovisiontransaction.claim_typename is not null, int_txclaimprovisiontransaction.claim_typename, '') || '",' ||
        '"claim_stplevel":'||'"'|| if(int_txclaimprovisiontransaction.claim_txstplevel is not null, int_txclaimprovisiontransaction.claim_txstplevel, '') || '",' ||
        '"lossdate":'||'"'|| if(int_txclaimprovisiontransaction.lossoccurrence_datetime is not null, int_txclaimprovisiontransaction.lossoccurrence_datetime, '') || '",' ||
        '"notificationdate":'||'"'|| if(int_txclaimprovisiontransaction.lossnotification_receptiondatetime is not null, int_txclaimprovisiontransaction.lossnotification_receptiondatetime, '') || '",' ||
        '"claim_closedate":'||'"'|| if(int_txclaimprovisiontransaction.claim_effectiveperiodend is not null, int_txclaimprovisiontransaction.claim_effectiveperiodend, '') || '",' ||                
        '"lossnotification_method":'||'"'|| if(int_txclaimprovisiontransaction.lossnotification_method is not null, int_txclaimprovisiontransaction.lossnotification_method, '') || '",' ||
        '"claim_closedoutcome":'||'"'|| if(int_txclaimprovisiontransaction.claim_decisionreasondescription  is not null, int_txclaimprovisiontransaction.claim_decisionreasondescription , '') || '",' ||
        '"claimstatus_typecode":'||'"'|| if(int_txclaimprovisiontransaction.claimstatus_txtypecode   is not null, int_txclaimprovisiontransaction.claimstatus_txtypecode  , '') || '",' ||
        '"claimstatus_name":'||'"'|| if(int_txclaimprovisiontransaction.claimstatus_typename   is not null, int_txclaimprovisiontransaction.claimstatus_typename  , '') || '",' ||
        '"claim_createuser_username":'||'"'|| if(claimrole_createuser.assignedidentifier_identifier is not null, claimrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"claim_createuser_fullname":'||'"'|| if(claimrole_createuser.partyname_fullname is not null, claimrole_createuser.partyname_fullname, '') || '",' ||
        '"claim_assigneduser_username":'||'"'|| if(claimrole_assigneduser.assignedidentifier_identifier is not null, claimrole_assigneduser.assignedidentifier_identifier, '') || '",' ||
        '"claim_assigneduser_fullname":'||'"'|| if(claimrole_assigneduser.partyname_fullname is not null, claimrole_assigneduser.partyname_fullname, '') || '",' ||
        '"claim_assigned_group":'||'"'|| if(claimrole_assignedgroup.partyname_fullname is not null, claimrole_assignedgroup.partyname_fullname, '') || '",' ||        
        '"activity_createuser_username":'||'"'|| if(txclaimprovisiontransactionrole_createuser.assignedidentifier_identifier is not null, txclaimprovisiontransactionrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_createuser_fullname":'||'"'|| if(txclaimprovisiontransactionrole_createuser.partyname_fullname is not null, txclaimprovisiontransactionrole_createuser.partyname_fullname, '') || '",' ||
        '"activity_performer_username":'||'"'|| if(txclaimprovisiontransactionrole_createuser.assignedidentifier_identifier is not null, txclaimprovisiontransactionrole_createuser.assignedidentifier_identifier, '') || '",' ||
        '"activity_performer_fullname":'||'"'|| if(txclaimprovisiontransactionrole_createuser.partyname_fullname is not null, txclaimprovisiontransactionrole_createuser.partyname_fullname, '') || '",' ||
        '"productcode":'||'"'|| if(claimproduct.productspecification_productcode is not null, claimproduct.productspecification_productcode, '') || '",' ||
        '"productname":'||'"'|| if(claimproduct.productspecification_name is not null, claimproduct.productspecification_name, '') || '",' ||
        '"productgroupcode":'||'"'|| if(claimproduct.productgroupspecification_productcode is not null, claimproduct.productgroupspecification_productcode, '') || '",' ||
        '"productgroupname":'||'"'|| if(claimproduct.productgroupspecification_name is not null, claimproduct.productgroupspecification_name, '') || '",' ||
        '"costtypecode":'||'"'|| if(int_txclaimprovisiontransaction.txclaimprovisiontransaction_txcosttypecode is not null, int_txclaimprovisiontransaction.txclaimprovisiontransaction_txcosttypecode, '') || '",' ||
        '"costtypename":'||'"'|| if(int_txclaimprovisiontransaction.txclaimprovisiontransaction_txcosttypename is not null, int_txclaimprovisiontransaction.txclaimprovisiontransaction_txcosttypename, '') || '",' ||
        '"paymenttypecode":'||'"'|| if(int_txclaimprovisiontransaction.txclaimprovisiontransaction_txpaymenttypecode is not null, int_txclaimprovisiontransaction.txclaimprovisiontransaction_txpaymenttypecode, '') || '",' ||
        '"paymenttypename":'||'"'|| if(int_txclaimprovisiontransaction.txclaimprovisiontransaction_txpaymenttypename is not null, int_txclaimprovisiontransaction.txclaimprovisiontransaction_txpaymenttypename, '') || '"' ||
        if(int_txclaimprovisiontransactioncategories.category_json is not null, ',', '') ||
        if(int_txclaimprovisiontransactioncategories.category_json is not null, int_lossoccurrencecategories.category_json, '')  
    ||'}' as feature_json
    from
    int_txclaimprovisiontransaction
    left join
    int_lossoccurrencecategories
    on int_txclaimprovisiontransaction.claim_lossoccurrence_initiatinglossoccurrenceid = int_lossoccurrencecategories.lossoccurrence_id
    left join
    int_txclaimprovisiontransactioncategories
    on int_txclaimprovisiontransaction.activity_id = int_txclaimprovisiontransactioncategories.txclaimprovisiontransaction_id
    left join
    txclaimprovisiontransactionrole_createuser
    on int_txclaimprovisiontransaction.activity_id = txclaimprovisiontransactionrole_createuser.txclaimprovisiontransaction_id
    left join
    claimrole_createuser
    on int_txclaimprovisiontransaction.claim_id = claimrole_createuser.claim_id
    left join
    claimrole_assigneduser
    on int_txclaimprovisiontransaction.claim_id = claimrole_assigneduser.claim_id
    left join
    claimproduct
    on int_txclaimprovisiontransaction.claim_id = claimproduct.claim_id
    left join
    claims_with_claimcoverages
    on int_txclaimprovisiontransaction.claim_id = claims_with_claimcoverages.claim_id
    left join
    claimrole_assignedgroup
    on int_txclaimprovisiontransaction.claim_id = claimrole_assignedgroup.claim_id
    left join
    int_hist_claimlevelamounts
    on int_txclaimprovisiontransaction.txclaimprovisiontransaction_claim_includingclaimid = int_hist_claimlevelamounts.txclaimprovisionsummary_claim_includingclaimid
    and int_txclaimprovisiontransaction.ts >= int_hist_claimlevelamounts.meta_valid_from_dts
    and int_txclaimprovisiontransaction.ts < coalesce(int_hist_claimlevelamounts.meta_valid_to_dts, TIMESTAMP '9999-12-31 00:00:00.000')


), final as (
    select * from prepare_stream_feature_json
)

select * from final
