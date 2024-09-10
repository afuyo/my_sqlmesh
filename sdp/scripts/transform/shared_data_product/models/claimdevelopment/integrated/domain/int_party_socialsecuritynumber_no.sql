{{
  config(
    materialized = 'table',
    )
}}

with enr_party as (
    select
    *
    from {{ ref('enr_party') }}
    where party_txmetasource in ('GWNO')
    and party_txmetachange != 'Delete'

), enr_jt_party_txsocialsecuritynumber as (
    select
    *
    from {{ ref('enr_jt_party_txsocialsecuritynumber') }}

), enr_txsocialsecuritynumber as (
    select
    *
    from {{ ref('enr_txsocialsecuritynumber') }}
    where txsocialsecuritynumber_txmetasource in ('GWNO')
    and txsocialsecuritynumber_assignorcode = 'The Norwegian Tax Administration'
    and txsocialsecuritynumber_txmetachange != 'Delete'

), party_socialsecuritynumber as (
    select 
    enr_party.party_id, 
    enr_party.party_txmetasource,
    enr_txsocialsecuritynumber.txsocialsecuritynumber_identifier 
    from 
    enr_party
    inner join
    enr_jt_party_txsocialsecuritynumber
    on enr_party.party_id = enr_jt_party_txsocialsecuritynumber.jt_party_txsocialsecuritynumber_party  
    inner join
    enr_txsocialsecuritynumber
    on enr_jt_party_txsocialsecuritynumber.jt_party_txsocialsecuritynumber_txsocialsecuritynumber = enr_txsocialsecuritynumber.txsocialsecuritynumber_id 


), final as (
    select * from party_socialsecuritynumber
)

select * from final
