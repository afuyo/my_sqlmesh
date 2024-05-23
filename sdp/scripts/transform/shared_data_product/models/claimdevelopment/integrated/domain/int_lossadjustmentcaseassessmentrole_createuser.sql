{{
  config(
    materialized = 'table',
    )
}}

with enr_lossadjustmentcaseassessment as (
    select
    *
    from {{ ref('enr_lossadjustmentcaseassessment') }}
    where lossadjustmentcaseassessment_txmetasource in ('GWNO','GWDK')
    and lossadjustmentcaseassessment_txmetachange <> 'Delete'

), int_partyroleinactivity_obt as (
    select
    *
    from {{ ref('int_partyroleinactivity_obt') }}
    -- Captures only the User role from partyroleinactvity
    where partyroleinactivity_typename = 'User'
    and (jt_assignedidentifier_party_assignedidentifier like 'GWNO.CredentialID%'
    or jt_assignedidentifier_party_assignedidentifier like 'GWDK.CredentialID%')

), final as (
    select
    enr_lossadjustmentcaseassessment.lossadjustmentcaseassessment_id,
    int_partyroleinactivity_obt.partyroleinactivity_typename,
    int_partyroleinactivity_obt.party_partykind,
    int_partyroleinactivity_obt.partyname_fullname,
    int_partyroleinactivity_obt.partyname_givenname,
    int_partyroleinactivity_obt.partyname_surname,
    int_partyroleinactivity_obt.assignedidentifier_identifier
    from
    enr_lossadjustmentcaseassessment
    left join
    int_partyroleinactivity_obt
    on enr_lossadjustmentcaseassessment.lossadjustmentcaseassessment_id = int_partyroleinactivity_obt.partyroleinactivity_lossadjustmentcaseassessment_includingactivityid
)

select * from final
