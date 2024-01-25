{{
  config(
    materialized = 'table',
    )
}}

with categorymembership as (
    select
    *
    from {{ ref('enr_categorymembership') }}
    where categorymembership_txmetasource in ('PMS','GWNO')
    and categorymembership_txmetachange != 'Delete'

), category as (
    select
    *
    from {{ ref('enr_category') }}
    where category_txmetasource in ('PMS','GWNO')
    and category_txmetachange != 'Delete'

), category_array as (
    select categorymembership.categorymembership_txclaimprovisiontransaction_categorizedsubjectid as txclaimprovisiontransaction_id,
    listagg('"'||replace(lower(category.category_typename), ' ', '_')||'_typecode":"'||category.category_txtypecode||'","'||replace(lower(category.category_typename), ' ', '_')||'_name":"'||category.category_name||'"', ',') within group (order by category.category_typename) as category_json
    from
    categorymembership
    inner join
    category
    on categorymembership.categorymembership_category_includingcategoryid = category.category_id
    where categorymembership.categorymembership_txclaimprovisiontransaction_categorizedsubjectid is not null
    group by 1

), final as (
    select
    *
    from category_array

)

select * from final

