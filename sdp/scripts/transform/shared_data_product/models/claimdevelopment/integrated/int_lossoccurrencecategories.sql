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
    select categorymembership.categorymembership_lossoccurrence_categorizedsubjectid as lossoccurrence_id, array_agg('"'||category.category_typename || '": ' ||
        '{"txtypecode":"'||category.category_txtypecode||'","name":"'||category.category_name||'"}') as category_json
    from
    categorymembership
    inner join
    category
    on categorymembership.categorymembership_category_includingcategoryid = category.category_id
    where categorymembership.categorymembership_lossoccurrence_categorizedsubjectid is not null
    group by 1

), final as (
    select
    lossoccurrence_id,
    '{'||array_join(category_json, ',')||'}' feature_json
    from category_array

)

select * from final

