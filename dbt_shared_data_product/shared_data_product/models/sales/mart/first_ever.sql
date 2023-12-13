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
    from {{ ref('int_product_activity') }}
    where
        product='6055001005745'
    and
        activity = 'quote abandoned'
    and
        json_extract_scalar(feature_json, '$.insuranceagreement_txtypecode') = 'AFGA'

) , first_ever_inforce as (
    select
        join_product,
        join_cohort_id,
        min(cs.ts) as first_inforce_at
    from
        cohort c
        inner join {{ ref('int_product_activity') }} cs
            on c.join_product = cs.product
    where
        cs.activity = 'inforce'
    group by
        1,2
), first_ever_inforce_features as (
    select
        fe.join_product,
        fe.join_cohort_id,
        fe.first_inforce_at,
        s.activity,
        json_extract_scalar(s.feature_json, '$.insuranceagreement_txtypecode') as inuranceagreement_txtypecode_1,
		json_extract_scalar(s.feature_json, '$.version') as version_1,
		json_extract_scalar(s.feature_json, '$.agreement_activity_text') as agreement_activity_text_1,
		json_extract_scalar(s.feature_json, '$.insuranceagreement_typename') as insuranceagreement_typename_1
    from
        {{ ref('int_product_activity') }} s
        inner join first_ever_inforce fe
            on s.product = fe.join_product
            and s.ts = fe.first_inforce_at
    where
        s.activity = 'inforce'

) , final as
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
    fe.first_inforce_at,
    fe.activity as activity_1,
    fe.inuranceagreement_txtypecode_1,
    fe.version_1,
    fe.agreement_activity_text_1,
    fe.insuranceagreement_typename_1

from
    cohort c
    left outer join first_ever_inforce_features fe
        on c.join_product = fe.join_product
        and c.join_cohort_id = fe.join_cohort_id

)

select * from final