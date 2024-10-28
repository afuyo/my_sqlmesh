{{
  config(
    materialized = 'table',
    )
}}

with int_claim_activity_no as (
    select 
    activity_id,
    anonymous_claim_id claim_id,
    json_extract_scalar(feature_json, '$.line_category_name') kulanse
    from {{ ref('int_claim_activity_no') }}
    where json_extract_scalar(feature_json, '$.line_category_name') like 'Kulanse%'
    or json_extract_scalar(feature_json, '$.line_category_name') = 'Avtalefeil'
    or json_extract_scalar(feature_json, '$.line_category_name') = 'Skadefeil'

), enr_gwno_cc_transactionlineitem as (
    select
    'GWNO.TransactionLineItemID:'||cast(id as varchar) activity_id,
    transactionid,
    transactionamount
    from {{ ref('enr_gwno_cc_transactionlineitem') }}

), enr_gwno_cc_transaction as (
    select
    id,
    'GWNO.exposureID:'||cast(exposureid as varchar) claimcoverage_id
    from {{ ref('enr_gwno_cc_transaction') }}

), combine as (
    select 
    int_claim_activity_no.activity_id,
    int_claim_activity_no.claim_id,
    enr_gwno_cc_transaction.claimcoverage_id,
    int_claim_activity_no.kulanse,
    enr_gwno_cc_transactionlineitem.transactionamount
    from 
    int_claim_activity_no
    inner join
    enr_gwno_cc_transactionlineitem
    on int_claim_activity_no.activity_id = enr_gwno_cc_transactionlineitem.activity_id 
    inner join
    enr_gwno_cc_transaction
    on enr_gwno_cc_transaction.id = enr_gwno_cc_transactionlineitem.transactionid

), final as (
    select 
    *
    from
    combine
)

select * from final
