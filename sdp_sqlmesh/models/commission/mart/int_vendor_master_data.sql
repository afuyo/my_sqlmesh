MODEL (
  name commission.int_vendor_master_data,
  kind VIEW,
  cron '@daily'
);

SELECT
  '4000' AS company_code,
  party_identifier AS agent_number,
  party_fullname AS company_name,
  partyrolerelationshipstatus_reason AS status,
  productgroup_lineofbusiness AS agent_type,
  rolecategory_name AS agent_category,
  'NO' AS country,
  'Norwegian' AS language,
  manager_party_identifier AS manager,
  employmentrelationship_effectiveperiodstart AS hire_date,
  employmentrelationship_effectiveperiodend AS termination_date,
  txemailaddress_identifier AS email,
  streetaddress_name1 AS address_field1,
  streetaddress_name2 AS address_field2,
  postcode_assignedcode AS postal_code,
  telephonenumber_fullnumber AS phone_number,
  'NO' AS country_tryg
FROM sdp.commission.int_agentno
WHERE
  is_current = 1
  AND (
    (
      productgroup_lineofbusiness = '18' AND rolecategory_name = '05'
    )
    OR (
      productgroup_lineofbusiness = '19' AND rolecategory_name IN ('22', '26')
    )
    OR (
      productgroup_lineofbusiness = '72' AND rolecategory_name = '05'
    )
  )
