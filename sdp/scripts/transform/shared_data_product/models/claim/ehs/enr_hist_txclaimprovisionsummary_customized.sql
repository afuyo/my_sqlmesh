with source as (
select * from {{ ref('stg_hist_txclaimprovisionsummary') }}

),
staging as(
select
          claim_includingclaimid as txclaimprovisionsummary_claim_includingclaimid,
          claimcoverage_comprisedclaimcomponentid as txclaimprovisionsummary_claimcoverage_comprisedclaimcomponentid,
          id as txclaimprovisionsummary_id,
          txamount as txclaimprovisionsummary_txamount,
          txamountcurrency as txclaimprovisionsummary_txamountcurrency,
          txclaimprovisionspecification_basedonid as txclaimprovisionsummary_txclaimprovisionspecification_basedonid,
          txmetachange as txclaimprovisionsummary_txmetachange,
          txmetasource as txclaimprovisionsummary_txmetasource,
          txmetastarteventtime as txclaimprovisionsummary_txmetastarteventtime,
          typename as txclaimprovisionsummary_typename,
          meta_load_dts as meta_load_dts
  ,meta_load_dts as meta_valid_from_dts
from
    source
),
historized as (
select
     *
    ,lag(meta_valid_from_dts) over (partition by txclaimprovisionsummary_id order by meta_valid_from_dts desc) as meta_valid_to_dts

from
    staging
),
final as (
  select
   *
  from
  historized
)
 select
   *
 from
   final


-- depends_on: "iceberg"."sdp"."all_cols_renamed"