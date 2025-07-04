MODEL (
  name commission.int_vendor_master_data,
  kind VIEW,
  cron '@daily'
);

WITH all_agents AS (
  SELECT
    *
  FROM sdp.commission.int_agentno
  WHERE
    is_current = 1
)
SELECT
  '4000' AS company_code,
  employee.party_identifier AS agent_number,
  employee.party_fullname AS employee_name,
  CASE
    WHEN employee.manager_party_identifier = 0
    THEN employee.party_fullname
    ELSE manager.party_fullname
  END AS company_name,
  employee.partyrolerelationshipstatus_reason AS status,
  employee.productgroup_lineofbusiness AS agent_type,
  employee.rolecategory_name AS agent_category,
  'NO' AS country,
  'Norwegian' AS language,
  employee.manager_party_identifier AS manager_number,
  employee.employmentrelationship_effectiveperiodstart AS hire_date,
  employee.employmentrelationship_effectiveperiodend AS termination_date,
  employee.txemailaddress_identifier AS email,
  employee.streetaddress_name1 AS address_field1,
  employee.streetaddress_name2 AS address_field2,
  employee.postcode_assignedcode AS postal_code,
  employee.telephonenumber_fullnumber AS phone_number,
  'NO' AS country_tryg
FROM all_agents AS employee
LEFT JOIN all_agents AS manager
  ON employee.manager_party_identifier = manager.party_identifier
