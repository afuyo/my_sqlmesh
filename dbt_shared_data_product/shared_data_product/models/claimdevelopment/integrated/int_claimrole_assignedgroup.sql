{{
  config(
    materialized = 'table',
    )
}}

with claim as (
    select
    *
    from {{ ref('enr_claim') }}
    where claim_txmetasource in ('PMS','GWNO')
    and claim_txmetachange != 'Delete'

), partyroleinclaim as (
    select
    *
    from {{ ref('enr_partyroleinclaim') }}
    where partyroleinclaim_txmetasource in ('PMS','GWNO')
    and partyroleinclaim_txmetachange != 'Delete'

), party as (
    select
    *
    from {{ ref('enr_party') }}
    where party_txmetasource in ('PMS','GWNO')
    and party_txmetachange != 'Delete'

), childorganization as (
    select
    *
    from {{ ref('enr_childorganization') }}
    where childorganization_txmetasource = 'GWNO'
    and childorganization_txmetachange != 'Delete'

), partyname as (
    select
    *
    from {{ ref('enr_partyname') }}
    where partyname_txmetasource in ('PMS','GWNO')
    and partyname_txmetachange != 'Delete'

), final as (
    select
    claim.claim_id,
    claim.claim_identifier ,
    partyroleinclaim.partyroleinclaimkind ,
    partyroleinclaim.partyroleinclaim_typename ,
    party.partykind ,
    childorganization.childorganization_id,
    partyname.partyname_fullname
    from
    claim
    left join
    partyroleinclaim
    on claim.claim_id = partyroleinclaim.claim_involvingclaimbaseid
    left join
    party
    on partyroleinclaim.party_playingpartyid = party.party_id
    left join
    childorganization
    on party.party_id = childorganization.party_playingpartyid
    left join
    partyname
    on childorganization.partyname_nameid = partyname.partyname_id
    where partyroleinclaim.partyroleinclaim_typename = 'Group'
    and claim.claim_txmetasource = 'GWNO'

)

select * from final
