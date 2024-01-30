{{
  config(
    materialized = 'table',
    )
}}

with categories as (
    select
    *
    from {{ ref('int_categories') }}

), category_array as (
    select categorymembership_txclaimprovisiontransaction_categorizedsubjectid as txclaimprovisiontransaction_id,
    listagg('"'||replace(lower(categories.category_typename), ' ', '_')||'_typecode":"'||categories.category_txtypecode||'","'||replace(lower(categories.category_typename), ' ', '_')||'_name":"'||categories.category_name||'"', ',') within group (order by categories.category_typename) as category_json
    from
    categories
    -- This ensures that we only get categories relatated TxClaimProvisionTransaction
    where categorymembership_txclaimprovisiontransaction_categorizedsubjectid is not null
    group by 1

), final as (
    select
    *
    from category_array

)

select * from final

