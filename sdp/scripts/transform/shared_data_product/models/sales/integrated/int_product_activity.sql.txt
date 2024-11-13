{{
  config(
    materialized = 'table',
    )
}}

with union_bundled_items as
(
    {{dbt_utils.union_relations(
        relations=[
            ref('int_product_quoted_stream'),
            ref('int_product_offered_stream'),
            ref('int_product_offer_cancelled_stream'),
            ref('int_product_inforce_stream'),
            ref('int_product_abandoned_stream'),
            ref('int_product_winback_stream'),
            ref('int_product_policy_cancelled_stream'),
            ref('int_product_customer_rejected_stream')

        ],
    )}}

), final as (

    select * from union_bundled_items

) select * from final