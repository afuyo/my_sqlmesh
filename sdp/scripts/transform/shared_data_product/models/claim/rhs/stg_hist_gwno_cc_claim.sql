{{
  config(
    materialized = 'table',
    )
}}

with base as (
    select
    *
    from iceberg.dbo.ui_guidewire_cda_topics_ncs_gwno_cc_cc_claim dedup_sub

), dedup as (
    select
    *,
    cast(from_unixtime(updatetime/1000000) as timestamp(6)) as meta_load_dts
    from base

), final as (
    select *
    from dedup
)
    select * from final
