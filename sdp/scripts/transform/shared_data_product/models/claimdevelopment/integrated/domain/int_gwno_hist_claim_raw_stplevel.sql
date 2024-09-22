{{
  config(
    materialized = 'table',
    )
}}

with cc_claim as (
    select
    id,
    claimnumber,
    stplevel_tco,
    meta_valid_from_dts,
    meta_valid_to_dts 
    from {{ ref('enr_hist_gwno_cc_claim') }}

), cctl_stplevel_tco as (
    select
    distinct
    id,
    l_nb_no
    from {{ ref('enr_gwno_cctl_stplevel_tco') }}

), final as (
    select 
    'GWNO.ClaimID:'||cast(cc_claim.id as varchar) claim_id,
    cc_claim.claimnumber,
    cc_claim.stplevel_tco,
    cctl_stplevel_tco.l_nb_no,
    cc_claim.meta_valid_from_dts,
    coalesce(cc_claim.meta_valid_to_dts, TIMESTAMP '9999-12-31 00:00:00.000') as meta_valid_to_dts 
    from
    cc_claim
    left join
    cctl_stplevel_tco
    on cc_claim.stplevel_tco = cctl_stplevel_tco.id
)

select * from final
