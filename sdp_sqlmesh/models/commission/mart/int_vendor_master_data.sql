MODEL (
  name commission.int_vendor_master_data,
  kind VIEW,
  cron '@daily'
);

WITH all_agents_no AS (
  SELECT
    *
  FROM sdp.commission.int_agentno
  WHERE
    is_current = 1
)
SELECT
  '4000' AS company_code,
  employee.party_identifier AS agent_number,
  NULL AS username,
  NULL AS employee_firstname,
  employee.party_fullname AS employee_lastname,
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
  'NO' AS country_tryg,
  NULL AS business_unit_number,
  NULL AS business_unit_name,
  NULL AS cost_center_number,
  NULL AS cost_center_name,
  NULL AS department_number,
  NULL AS depratment_name,
  NULL AS division_number,
  NULL AS division_name,
  NULL AS bagentur,
  NULL AS tagentur,
  NULL AS customstring37,
  NULL AS employyee_number,
  NULL AS contracttype,
  NULL AS bank_key,
  NULL AS bank_account,
  NULL AS cvr_nummber,
  NULL AS city,
  NULL AS payout
FROM all_agents_no AS employee
LEFT JOIN all_agents_no AS manager
  ON employee.manager_party_identifier = manager.party_identifier
UNION ALL
SELECT
  assignedidentifier_identifier_company AS company_code,
  NULL AS agent_number,
  party_fullname AS username,
  party_firstname AS employee_firstname,
  party_lastname AS employee_lastname,
  NULL AS company_name,
  employmentrelationship_description AS status,
  NULL AS agent_type,
  NULL AS agent_category,
  'DK' AS country,
  'Danish' AS language,
  NULL AS manager_number,
  employmentrelationship_effectiveperiodstart AS hire_date,
  employmentrelationship_effectiveperiodend AS termination_date,
  NULL AS email,
  NULL AS address_field1,
  NULL AS address_field2,
  NULL AS postal_code,
  NULL AS phone_number,
  'DK' AS country_tryg,
  assignedidentifier_identifier_businessunit AS business_unit_number,
  party_fullname_businessunit AS business_unit_name,
  assignedidentifier_identifier_costcenter AS cost_center_number,
  party_fullname_costcenter AS cost_center_name,
  assignedidentifier_identifier_department AS department_number,
  party_fullname_department AS depratment_name,
  assignedidentifier_identifier_division AS division_number,
  party_fullname_division AS division_name,
  assignedidentifier_identifier_bagentur AS bagentur,
  assignedidentifier_identifier_tagentur AS tagentur,
  customstring37,
  party_identifier AS employyee_number,
  contracttype,
  NULL AS bank_key,
  NULL AS bank_account,
  NULL AS cvr_nummber,
  NULL AS city,
  NULL AS payout
FROM sdp.commission.int_employee_dk
UNION ALL
SELECT
  assignedidentifier_identifier_company AS company_code,
  NULL AS agent_number,
  NULL AS username,
  party_firstname AS employee_firstname,
  party_lastname AS employee_lastname,
  NULL AS company_name,
  employmentrelationship_description AS status,
  NULL AS agent_type,
  NULL AS agent_category,
  country_alphalsocode AS country,
  'Danish' AS language,
  NULL AS manager_number,
  employmentrelationship_effectiveperiodstart AS hire_date,
  employmentrelationship_effectiveperiodend AS termination_date,
  txemailaddress_identifier AS email,
  streetaddress_name1 AS address_field1,
  NULL AS address_field2,
  postcode_assignedcode AS postal_code,
  telephonenumber_fullnumber AS phone_number,
  'DK' AS country_tryg,
  assignedidentifier_identifier_businessunit AS business_unit_number,
  party_fullname_businessunit AS business_unit_name,
  assignedidentifier_identifier_costcenter AS cost_center_number,
  NULL AS cost_center_name,
  assignedidentifier_identifier_department AS department_number,
  party_fullname_department AS depratment_name,
  assignedidentifier_identifier_division AS division_number,
  party_fullname_division AS division_name,
  assignedidentifier_identifier_bagentur AS bagentur,
  assignedidentifier_identifier_tagentur AS tagentur,
  NULL AS customstring37,
  assignedidentifier_identifier_employee_number AS employyee_number,
  NULL AS contracttype,
  assignedidentifier_identifier_bankkey AS bank_key,
  accountagreement_identifier AS bank_account,
  txsocialsecuritynumber_identifier AS cvr_nummber,
  postcode_name AS city,
  payout AS payout
FROM sdp.commission.int_agent_dk
