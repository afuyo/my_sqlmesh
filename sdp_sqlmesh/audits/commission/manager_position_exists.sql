AUDIT (
  name manager_position_exists,
  blocking TRUE
);

SELECT DISTINCT
  managername
FROM sdp.commission.int_agentno_position_transactions
WHERE
  NOT managername IN (
    SELECT
      positionname
    FROM sdp.commission.int_agentno_position_transactions
  )
