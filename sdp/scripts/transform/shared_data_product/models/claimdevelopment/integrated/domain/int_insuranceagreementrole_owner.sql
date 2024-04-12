{{
  config(
    materialized = 'table',
    )
}}

with enr_insuranceagreement  as (
    select
    *
    from {{ ref('enr_insuranceagreement') }}
    where insuranceagreement_txmetasource = 'PMS'
    and insuranceagreement_txmetachange != 'Delete'
    and insuranceagreement_typename = 'Versioned Agreement'

), int_partyroleinagreement_obt as (
    select
    *
    from {{ ref('int_partyroleinagreement_obt') }}
    -- Captures only the Owner role from partyroleinagreement
    where partyroleinagreement_partyroleinagreementkind = 'Agreement Holder'
    --where partyroleinagreement_partyroleinagreementkind = 'Owner'
    and jt_assignedidentifier_party_assignedidentifier like 'KN.VN_KUNDENR%'

), final as (
    select
    enr_insuranceagreement.insuranceagreement_id,
    --int_partyroleinagreement_obt.partyroleinagreement_typename,
    int_partyroleinagreement_obt.partyroleinagreement_partyroleinagreementkind,
    int_partyroleinagreement_obt.party_partykind,
    int_partyroleinagreement_obt.partyname_fullname,
    int_partyroleinagreement_obt.partyname_givenname,
    int_partyroleinagreement_obt.partyname_surname,
    int_partyroleinagreement_obt.assignedidentifier_identifier
    from
    enr_insuranceagreement
    left join
    int_partyroleinagreement_obt
    on enr_insuranceagreement.insuranceagreement_id = int_partyroleinagreement_obt.partyroleinagreement_insuranceagreement_includingagreementbaseid
)

select * from final
