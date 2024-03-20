MODEL (
    name sqlmesh_example.agr_inc,
    kind INCREMENTAL_BY_TIME_RANGE (
        time_column meta_load_dts
    ),
    start '2020-01-01',
    cron '@hourly',
    grain (txagreementidentifier, meta_load_dts)
);

SELECT
    txagreementidentifier ,
    cnt,
    kafka_timestamp,
    'z' as z1,
    cast(from_unixtime(kafka_timestamp/1000) as timestamp(6))as meta_load_dts,
FROM
    sqlmesh_example.agr_seed
WHERE
    from_unixtime(kafka_timestamp/1000) between @start_date and @end_date