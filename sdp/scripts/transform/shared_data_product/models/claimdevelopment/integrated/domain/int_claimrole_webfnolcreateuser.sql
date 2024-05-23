{{
  config(
    materialized = 'table',
    )
}}

with enr_claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('PMS','GWDK','GWNO')
    and claim_txmetachange <> 'Delete'

), int_partyroleinclaim_obt as (
    select
    *
    from {{ ref('int_partyroleinclaim_obt') }}
    -- Captures only the WebFNOL Create Username User role from partyroleinclaim
    where partyroleinclaim_typename = 'WebFNOL Create Username'
    and jt_assignedidentifier_party_assignedidentifier <> 'SUCCESSFACTOR.USERNAME:NULL'
    --and (jt_assignedidentifier_party_assignedidentifier like 'GWNO.CredentialID%'
    --or jt_assignedidentifier_party_assignedidentifier like 'GWDK.CredentialID%')

), final as (
    select
    enr_claim.claim_id,
    enr_claim.claim_identifier,
    int_partyroleinclaim_obt.partyroleinclaim_partyroleinclaimkind,
    int_partyroleinclaim_obt.partyroleinclaim_typename,
    int_partyroleinclaim_obt.party_partykind,
    int_partyroleinclaim_obt.partyname_fullname,
    int_partyroleinclaim_obt.partyname_givenname,
    int_partyroleinclaim_obt.partyname_surname,
    substring(int_partyroleinclaim_obt.jt_assignedidentifier_party_assignedidentifier, 24) assignedidentifier_identifier
    --int_partyroleinclaim_obt.assignedidentifier_identifier
    from
    enr_claim
    inner join
    int_partyroleinclaim_obt
    on enr_claim.claim_id = int_partyroleinclaim_obt.partyroleinclaim_claim_involvingclaimbaseid
)

select * from final
