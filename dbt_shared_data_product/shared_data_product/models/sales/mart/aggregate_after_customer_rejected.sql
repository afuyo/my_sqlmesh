{{
  config(
    materialized = 'table',
    )
}}
with cohort as (

    select
        activity_id,
        ts as activity_timestamp,
        activity,
        product,
        activity_occurrence,
        json_extract_scalar(feature_json, '$.insuranceagreement_txtypecode') as inuranceagreement_txtypecode,
		json_extract_scalar(feature_json, '$.version') as version,
		json_extract_scalar(feature_json, '$.agreement_activity_text') as agreement_activity_text,
		json_extract_scalar(feature_json, '$.insuranceagreement_typename') as insuranceagreement_typename,
        ts                   as join_ts,
        activity_id          as join_cohort_id,
        product              as join_product,
        activity_repeated_at as join_cohort_next_ts
    from {{ ref('int_product_activity3') }}
    where
       -- product='6055001005745'
    --and
        activity = 'customer rejected'
    and
        json_extract_scalar(feature_json, '$.insuranceagreement_txtypecode') = 'AFGA'

), aggregate_inforce_before as (
    select
        join_product,
        join_cohort_id,
        count(cs.ts) as count_inforce
    from
        cohort c
        inner join {{ ref('int_product_activity3') }} cs
            on c.join_product = cs.product
            and cs.ts >= join_ts
    where
        cs.activity = 'inforce'
    --and
      --  cs.product='6055001005745'
    group by
        1,2
), final as
(
    select
    c.activity_timestamp,
    c.product,
    c.activity,
    c.inuranceagreement_txtypecode,
    c.activity_occurrence,
    c.version,
    c.agreement_activity_text,
    c.insuranceagreement_typename,
    c.join_cohort_id,
    fe.count_inforce

from
    cohort c
    left outer join aggregate_inforce_before fe
        on c.join_product = fe.join_product
        and c.join_cohort_id = fe.join_cohort_id

)

select * from final