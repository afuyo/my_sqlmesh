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
    from {{ source('dbo', 'txclaimprovisionsummary') }}
        where
          txmetasource is not null
    {{dbt_utils.group_by(12)}}

)

  , dedup as (
    select
        *,
       {{ convert_string_to_timestamp('txmetastarteventtime') }} as meta_load_dts
    from base

) , final as (
    select *
    from dedup
    
)
    select * from final
