
{{
  config(
    materialized = 'table',
    )
}}

with source as (
    select *
    from "iceberg"."sdp"."stg_jt_insuranceagreement_txagreementidentifier"


),
renamed as(
select

          insuranceagreement as jt_insuranceagreement_fk,

          meta_load_dts as meta_load_dts,

          txagreementidentifier as jt_txagreementidentifier_fk

from
    source
),
final as (
  select
    *
  from renamed
  where
    renamed.jt_txagreementidentifier_fk = (
        select
            max(insuranceagreement_fk)
        from "iceberg"."sdp"."enr_txagreementadministrativeactivity" t
        where
            renamed.jt_txagreementidentifier_fk = t.insuranceagreement_fk
        group by insuranceagreement_fk
    )
)
 select
   *
 from
   final


