AUDIT (
  name min_number_of_agents,
  blocking FALSE
);

WITH agents AS (
  SELECT
    COUNT(DISTINCT position_name) AS number_of_agents
  FROM sdp.commission.int_agentno_position
  WHERE
    (
      party_identifier = 40646 OR manager_party_identifier = 40646
    )
    AND is_current = 1
    AND partyrolerelationshipstatus_reason = '1'
)
SELECT
  *
FROM agents
WHERE
  number_of_agents < 40
