
{{
  config(
    materialized = 'table',
    )
}}
with enr_insuranceagreement as (
    select

    insuranceagreement_creationdatetime,

    effectiveperiodend,

    effectiveperiodstart,

    insuranceagreement_id,

    product_nr,

    meta_load_dts,

    productspecification_fk,

    'txmetasource' as txmetasource,

    insuranceagreement_starteventtime,

    insuranceagreement_txtypecode,

    insuranceagreement_typename,

    version

    from iceberg.sdp.enr_insuranceagreement
),


 enr_partyroleinagreement as (
    select

    partyroleinagreement_id,

    partyroleinagreement_insuranceagreement_fk,

    meta_load_dts,

    partyroleinagreement_party_fk,

    partyroleinagreementkind,

    playingpartypartykey,

    rolekey,

    txmetasource

    from iceberg.sdp.enr_partyroleinagreement
 ),


 enr_party as (
    select

    assignedidentifier_fk,

    party_creationdatetime,

    party_id,

    meta_load_dts,

    party_partykey,

    partykind,

    party_txglobaltypename,

    txmetasource

    from iceberg.sdp.enr_party
 ),


 enr_partyname as (
    select

    fullname,

    partyname_id,

    meta_load_dts,

    middlename,

    organizationunit_fk,

    partyname_party_fk,

    partynamekind,

    surname,

    txmetasource

    from iceberg.sdp.enr_partyname
 )

, final_join as (
    select

                    enr_insuranceagreement.insuranceagreement_creationdatetime ,

                    enr_insuranceagreement.effectiveperiodend ,

                    enr_insuranceagreement.effectiveperiodstart ,

                    enr_insuranceagreement.insuranceagreement_id ,

                    enr_insuranceagreement.product_nr ,

                    enr_insuranceagreement.productspecification_fk ,

                    enr_insuranceagreement.insuranceagreement_starteventtime ,

                    enr_insuranceagreement.insuranceagreement_txtypecode ,

                    enr_insuranceagreement.insuranceagreement_typename ,

                    enr_insuranceagreement.version ,



                    enr_partyroleinagreement.partyroleinagreement_id,

                    enr_partyroleinagreement.partyroleinagreement_insuranceagreement_fk,

                    enr_partyroleinagreement.partyroleinagreement_party_fk,

                    enr_partyroleinagreement.partyroleinagreementkind,

                    enr_partyroleinagreement.playingpartypartykey,

                    enr_partyroleinagreement.rolekey
            ,


                    enr_party.assignedidentifier_fk,

                    enr_party.party_creationdatetime,

                    enr_party.party_id,

                    enr_party.party_partykey,

                    enr_party.partykind,

                    enr_party.party_txglobaltypename
            ,


                    enr_partyname.fullname,

                    enr_partyname.partyname_id,

                    enr_partyname.middlename,

                    enr_partyname.organizationunit_fk,

                    enr_partyname.partyname_party_fk,

                    enr_partyname.partynamekind,

                    enr_partyname.surname

    ,
     greatest(coalesce(enr_partyroleinagreement.meta_load_dts, enr_party.meta_load_dts, enr_partyname.meta_load_dts, enr_insuranceagreement.meta_load_dts), coalesce(enr_party.meta_load_dts, enr_partyname.meta_load_dts, enr_insuranceagreement.meta_load_dts, enr_partyroleinagreement.meta_load_dts), coalesce(enr_partyname.meta_load_dts, enr_insuranceagreement.meta_load_dts, enr_partyroleinagreement.meta_load_dts, enr_party.meta_load_dts), coalesce(enr_insuranceagreement.meta_load_dts, enr_partyroleinagreement.meta_load_dts, enr_party.meta_load_dts, enr_partyname.meta_load_dts))

 as meta_load_dts
  ,  row_number() over (partition by partyroleinagreement_insuranceagreement_fk) as lbnr
    from enr_insuranceagreement

        left join enr_partyroleinagreement on



            enr_insuranceagreement.insuranceagreement_id = enr_partyroleinagreement.partyroleinagreement_insuranceagreement_fk




        left join enr_party on



            enr_partyroleinagreement.playingpartypartykey = enr_party.party_id




        left join enr_partyname on



            enr_party.party_id = enr_partyname.partyname_party_fk




     where





            enr_partyroleinagreement.partyroleinagreementkind
            =
            'Forsikringstager'


)

select * from final_join
where lbnr = 1