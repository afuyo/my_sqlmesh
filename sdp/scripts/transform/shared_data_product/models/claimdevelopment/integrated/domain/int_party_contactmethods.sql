{{
  config(
    materialized = 'table',
    )
}}

with enr_contactmethod as (
    select
    *
    from {{ ref('enr_contactmethod') }}
    where contactmethod_txmetasource in ('GWDK','GWNO')
    and contactmethod_txmetachange != 'Delete'

), enr_telephonenumber as (
    select
    *
    from {{ ref('enr_telephonenumber') }}
    where telephonenumber_txmetasource in ('GWDK','GWNO')
    and telephonenumber_txmetachange != 'Delete'

), enr_uniformresourcelocator as (
    select
    *
    from {{ ref('enr_uniformresourcelocator') }}
    where uniformresourcelocator_txmetasource in ('GWDK','GWNO')
    and uniformresourcelocator_txmetachange != 'Delete'

), party_contactmethods as (
    select 
    cm.contactmethod_id,
    cm.contactmethod_party_preferringpartyid,
    cm.contactmethod_typename,
    cm.contactmethod_contactmethodkind,
    cm.contactmethod_txglobaltypename,
    tn.telephonenumber_identifier,
    url.uniformresourcelocator_identifier
    from enr_contactmethod cm 
    left join
    enr_telephonenumber tn
    on cm.contactmethod_telephonenumber_telephonenumberid = tn.telephonenumber_id
    left join
    enr_uniformresourcelocator url
    on cm.contactmethod_uniformresourcelocator_uniformresourcelocatorid = url.uniformresourcelocator_id  

), final as (
    select * from party_contactmethods
)

select * from final
