{{
  config(
    materialized = 'table',
    )
}}

with int_lossadjustmentcaseassessment as (
    select
    claim_identifier ,
    lossadjustmentcaseassessment_id ,
    SUBSTR(lossadjustmentcaseassessment_id, position('Context' in lossadjustmentcaseassessment_id)+7, position(':' in lossadjustmentcaseassessment_id) - (position('Context' in lossadjustmentcaseassessment_id)+7)) AS eventtype,
    case lossadjustmentcaseassessment_typename
        when 'Custom' then lossadjustmentcaseassessment_txcustomtypename
        else lossadjustmentcaseassessment_typename
        end as activity_type,
    --lossadjustmentcaseassessment_activityperiodstartlocal,
    --date_add('millisecond', 1, loss.lossadjustmentcaseassessment_activityperiodstartlocal),
    --loss.lossadjustmentcaseassessment_activityperiodstartlocal at time zone 'Europe/Oslo',
    --rank() over(partition by claim_identifier, lossadjustmentcaseassessment_activityperiodstartlocal  order by lossadjustmentcaseassessment_activityperiodstartlocal , lossadjustmentcaseassessment_id asc) as seq,
    date_add('millisecond', rank() over(partition by claim_identifier, lossadjustmentcaseassessment_activityperiodstartlocal  order by lossadjustmentcaseassessment_activityperiodstartlocal , lossadjustmentcaseassessment_id asc)-1, lossadjustmentcaseassessment_activityperiodstartlocal) as lossadjustmentcaseassessment_activityperiodstartlocal_nudged
    from {{ ref('int_lossadjustmentcaseassessment') }}

), final as (
    select * from int_lossadjustmentcaseassessment
)

select * from final
