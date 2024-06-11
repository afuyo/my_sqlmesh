MODEL (
    name sqlmesh_example.incremental_model1,
    kind FULL,
    grain (id, event_date)
);

SELECT
    8 id,
    item_id,
    event_date,
FROM
    sqlmesh_example.seed_model

