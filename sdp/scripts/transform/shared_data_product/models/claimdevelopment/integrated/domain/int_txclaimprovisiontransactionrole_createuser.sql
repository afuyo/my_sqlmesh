{{
  config(
    materialized = 'table',
    )
}}

with enr_txclaimprovisiontransaction as (
    select
    *
    from {{ ref('enr_txclaimprovisiontransaction') }}
    where txclaimprovisiontransaction_txmetasource in ('GWNO','GWDK')
    and txclaimprovisiontransaction_txmetachange <> 'Delete'

), int_partyroleinclaim_obt as (
    select
    *
    from {{ ref('int_partyroleinclaim_obt') }}
    -- Captures only the User role from partyroleinclaim
    where partyroleinclaim_typename = 'User'
    and (jt_assignedidentifier_party_assignedidentifier like 'GWNO.CredentialID%'
    or jt_assignedidentifier_party_assignedidentifier like 'GWDK.CredentialID%')

), final as (
    select
    enr_txclaimprovisiontransaction.txclaimprovisiontransaction_id,
    int_partyroleinclaim_obt.partyroleinclaim_typename,
    int_partyroleinclaim_obt.party_partykind,
    int_partyroleinclaim_obt.partyname_fullname,
    int_partyroleinclaim_obt.partyname_givenname,
    int_partyroleinclaim_obt.partyname_surname,
    int_partyroleinclaim_obt.assignedidentifier_identifier
    from
    enr_txclaimprovisiontransaction
    left join
    int_partyroleinclaim_obt
    on enr_txclaimprovisiontransaction.txclaimprovisiontransaction_id = int_partyroleinclaim_obt.partyroleinclaim_txclaimprovisiontransaction_involvingclaimbaseid
)

select * from final
