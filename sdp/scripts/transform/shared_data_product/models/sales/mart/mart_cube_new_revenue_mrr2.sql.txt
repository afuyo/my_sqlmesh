{{
  config(
    materialized = 'view',
    )
}}

with base as 
(

    select *,
        lag(metric_value) over(partition by slice_value order by metric_date) as prev_metric_value

    from iceberg.sdp.mart_cube_new_customer
)  select * from base