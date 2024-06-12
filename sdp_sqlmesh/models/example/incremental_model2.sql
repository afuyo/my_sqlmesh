MODEL (
    name sqlmesh_example.incremental_model2,
    kind FULL,
    grain (id, event_date)
);

SELECT
    10 id,
    item_id,
    event_date,
FROM
    sqlmesh_example.seed_model

