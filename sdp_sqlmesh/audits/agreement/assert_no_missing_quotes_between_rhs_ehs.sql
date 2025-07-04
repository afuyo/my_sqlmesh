AUDIT (
  name assert_no_missing_quotes_between_rhs_ehs,
  blocking FALSE
);

WITH base AS (
  SELECT
    a.ab AS left_aktivitetnr
  FROM sdp.agreement.rhs_f028 AS a
  WHERE
    1 = 1 AND SUBSTRING(ag, 1, 4) IN ('2025', '2024') AND af = 'BEDA'
), validate AS (
  SELECT
    aktivitetnr AS right_aktivitetnr
  FROM sdp.agreement.ehs__tosca__deduped__sagstyrakt
  WHERE
    aktivitettype = 'BEDA'
), final AS (
  SELECT
    left_aktivitetnr,
    right_aktivitetnr
  FROM base
  LEFT JOIN validate
    ON base.left_aktivitetnr = validate.right_aktivitetnr
  WHERE
    right_aktivitetnr IS NULL
)
SELECT
  *
FROM final
