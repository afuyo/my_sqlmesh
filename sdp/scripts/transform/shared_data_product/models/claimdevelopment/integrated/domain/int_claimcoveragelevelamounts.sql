{{
  config(
    materialized = 'table',
    )
}}

with txclaimprovisionsummary as (
    select
    *
    from {{ ref('enr_txclaimprovisionsummary') }}
    where txclaimprovisionsummary_txmetasource in ('PMS','GWDK','GWNO')
    and txclaimprovisionsummary_txmetachange != 'Delete'

), txclaimprovisionspecification as (
    select
    *
    from {{ ref('enr_txclaimprovisionspecification') }}

), amounts as (
    select
    txclaimprovisionsummary.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid ,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Subrogation' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Reserve'
        then txclaimprovisionsummary_txamount else 0 end) as subrogation_reserve,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Subrogation' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Payment'
        then txclaimprovisionsummary_txamount else 0 end) as subrogation_payment,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Claim' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Reserve'
        then txclaimprovisionsummary_txamount else 0 end) as claim_reserve,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Claim' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Payment'
        then txclaimprovisionsummary_txamount else 0 end) as claim_payment,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Expense' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Reserve'
        then txclaimprovisionsummary_txamount else 0 end) as expense_reserve,
    sum(case when txclaimprovisionsummary.txclaimprovisionsummary_txtypecode = 'Expense' and txclaimprovisionspecification.txclaimprovisionspecification_typename = 'Payment'
        then txclaimprovisionsummary_txamount else 0 end) as expense_payment
    from
    txclaimprovisionsummary
    left join
    txclaimprovisionspecification
    on txclaimprovisionsummary.txclaimprovisionsummary_txclaimprovisionspecification_basedonid = txclaimprovisionspecification.txclaimprovisionspecification_id
        where txclaimprovisionsummary.txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid is not null
    group by 1

), final as (
    select
    txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid,
    subrogation_reserve,
    subrogation_payment,
    claim_reserve,
    claim_payment,
    expense_reserve,
    expense_payment,
    subrogation_reserve + subrogation_payment + claim_reserve + claim_payment + expense_reserve + expense_payment as total_amount_balance
    from amounts
)
select * from final
