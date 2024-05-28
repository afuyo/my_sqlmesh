{{
  config(
    materialized = 'table',
    )
}}

with int_partyroleinactivity_obt as (
    select
    *
    from {{ ref('int_partyroleinactivity_obt') }}
    -- Captures only specific role from partyroleinactvity
    where partyroleinactivity_typename = 'AssignedByUser'
    and partyroleinactivity_claimactivity_includingactivityid is not null
    and (jt_assignedidentifier_party_assignedidentifier like 'GWNO.CredentialID%'
    or jt_assignedidentifier_party_assignedidentifier like 'GWDK.CredentialID%')


), final as (
    select
    int_partyroleinactivity_obt.partyroleinactivity_claimactivity_includingactivityid as claimactivity_id,
    int_partyroleinactivity_obt.partyroleinactivity_typename,
    int_partyroleinactivity_obt.party_partykind,
    int_partyroleinactivity_obt.partyname_fullname,
    int_partyroleinactivity_obt.partyname_givenname,
    int_partyroleinactivity_obt.partyname_surname,
    int_partyroleinactivity_obt.assignedidentifier_identifier
    from
    int_partyroleinactivity_obt
)

select * from final
