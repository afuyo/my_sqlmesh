{{
  config(
    materialized = 'table',
    )
}}

with insuranceagreement as (
    select
    *
    from {{ ref('enr_insuranceagreement') }}
    where insuranceagreement_txmetasource = 'PMS'
    and insuranceagreement_txmetachange != 'Delete'
    and insuranceagreement_typename = 'Versioned Agreement'

), partyroleinagreement as (
    select
    *
    from {{ ref('enr_partyroleinagreement') }}
    where partyroleinagreement_txmetasource = 'PMS'
    and partyroleinagreement_txmetachange != 'Delete'

), party as (
    select
    *
    from {{ ref('enr_party') }}
    where party_txmetasource in ('PMS', 'KN')
    and party_txmetachange != 'Delete'

), partyname as (
    select
    *
    from {{ ref('enr_partyname') }}
    where partyname_txmetasource in ('PMS', 'KN')
    and partyname_txmetachange != 'Delete'

), jt_assignedidentifier_party as (
    select
    *
    from {{ ref('enr_jt_assignedidentifier_party') }}
    where jt_assignedidentifier_party_assignedidentifier like 'KN.VN_KUNDENR%'

), assignedidentifier as (
    select
    *
    from {{ ref('enr_assignedidentifier') }}
    where assignedidentifier_txmetasource = 'KN'
    --and assignedidentifier_typename = 'VN_KUNDENR'

), final as (
    select
    insuranceagreement_id,
    insuranceagreement_txmetasource,
    partyroleinagreement_partyroleinagreementkind,
    partyroleinagreement_typename,
    party_id,
    partyname_id,
    partyname_txmetasource,
    partyname_givenname,
    partyname_surname,
    partyname_fullname,
    assignedidentifier_identifier
    from
    insuranceagreement
    left join
    partyroleinagreement
    on insuranceagreement.insuranceagreement_id = partyroleinagreement.partyroleinagreement_insuranceagreement_includingagreementbaseid
    left join
    party
    on partyroleinagreement.partyroleinagreement_party_playingpartyid = party.party_id
    left join
    partyname
    on party.party_id = partyname.partyname_party_ownerid
    left join
    jt_assignedidentifier_party
    on party.party_id = jt_assignedidentifier_party.jt_assignedidentifier_party_party
    left join
    assignedidentifier
    on jt_assignedidentifier_party.jt_assignedidentifier_party_assignedidentifier = assignedidentifier.assignedidentifier_id

)

select * from final
