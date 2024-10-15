AUDIT (
  name assert_no_gaps_in_indexation,
  dialect trino
);

WITH windowed AS (
  SELECT
    indexation_target_year,
    indexation_code,
    indexation_base_year,
    indexation_typename,
    index_value,
    LAG(indexation_target_year) OVER (PARTITION BY indexation_code, indexation_base_year, indexation_typename ORDER BY indexation_target_year) AS prv
  FROM agreement.int_indexation
), validation_errors AS (
  SELECT
    *
  FROM windowed
  WHERE
    NOT (
      indexation_target_year = prv + 1
    ) AND index_value <> 1
)
SELECT
  *
FROM validation_errors
