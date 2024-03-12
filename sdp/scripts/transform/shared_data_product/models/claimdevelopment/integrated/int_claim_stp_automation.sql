{{
  config(
    materialized = 'table',
    )
}}

with int_claim_stp_classification as (
    select
    *
    from {{ ref('int_claim_stp_classification') }}    

), int_claim_automation_degree as (
    select
    *
    from {{ ref('int_claim_automation_degree') }}    

), int_claim_weighted_automation as (
    select
    *
    from {{ ref('int_claim_weighted_automation') }}    

), join_all as (
    select
    int_claim_stp_classification.*,
    int_claim_automation_degree.number_of_automated_activities,
    int_claim_automation_degree.total_number_of_activities,
    int_claim_automation_degree.automation_degree,
    int_claim_weighted_automation.sum_automated_equivalent_duration_sec,
    int_claim_weighted_automation.sum_manual_activity_duration_sec,
    int_claim_weighted_automation.weighted_automation
    from
    int_claim_stp_classification
    left join
    int_claim_automation_degree
    on int_claim_stp_classification.claim_number = int_claim_automation_degree.claim_number
    left join
    int_claim_weighted_automation
    on int_claim_stp_classification.claim_number = int_claim_weighted_automation.claim_number

), final as (
    select * from join_all
)

select * from final
