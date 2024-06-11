MODEL (
    name sqlmesh_example.full_model,
    kind FULL,
    grain item_id,
);

SELECT
    2 item_id,
    COUNT(DISTINCT id) AS num_orders,
FROM
    sqlmesh_example.incremental_model1
GROUP BY item_id
union
SELECT
    item_id,
    COUNT(DISTINCT id) AS num_orders,
FROM
    sqlmesh_example.incremental_model2
GROUP BY item_id


/*
1. deploy full code, plan prod
2. change im1 and plan dev1
3. change im2 only, revert im1 change, and plan dev2
4. change both im1 and im2, and plan prod (check how it works)
*/