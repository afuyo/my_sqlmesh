{{
  config(
    materialized = 'table',
    )
}}

with base as (
    select
    
        claim_includingclaimid,
    
        claimcoverage_comprisedclaimcomponentid,
    
        id,
    
        kafka_partition,
    
        kafka_timestamp,
    
        txamount,
    
        txamountcurrency,
    
        txclaimprovisionspecification_basedonid,
    
        txmetachange,
    
        txmetasource,
    
        txmetastarteventtime,
    
        typename,
    
        max(kafka_offset) as kafka_offset
    from "iceberg"."dbo"."txclaimprovisionsummary" source_
     
        where
          txmetasource is not null
    

    group by 1,2,3,4,5,6,7,8,9,10,11,12

  )
  , dedup as (
    select
        *,
    
       --current_timestamp(6) as meta_load_dts
       {{ convert_string_to_timestamp('txmetastarteventtime') }} as meta_load_dts
    from base
) , final as (
    select *
    from dedup
    
)
    select * from final
