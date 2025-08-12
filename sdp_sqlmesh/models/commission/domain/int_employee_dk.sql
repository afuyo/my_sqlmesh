MODEL (
  name commission.int_employee_dk,
  kind VIEW,
  cron '@daily'
);

@DEF(mapping_name, int_employee_dk);

@DEF(mapping_file, "sdp_sqlmesh/models/commission/tryg_employee_dk.yaml");

WITH base AS (
  SELECT
    emp.userid,
    empjob.usernav_username,
    empjob.company,
    empjob.contracttype,
    empjob.businessunit,
    bu.name AS businessunit_name,
    empjob.costcenter,
    cost_center.name AS costcenter_name,
    empjob.department,
    dept.name AS department_name,
    empjob.division,
    div.name AS division_name,
    empjob.emplstatus,
    emp.startdate,
    emp.enddate,
    empjob.bagentur,
    empjob.tegningsagentur,
    empjob.customstring37,
    empjob.usernav_firstname,
    empjob.usernav_lastname
  FROM party.ehs_employment_dk AS emp
  JOIN sdp.agreement.ehs__sf__deduped__empjob_usernav AS empjob
    ON emp.userid = empjob.usernav_userid
  JOIN party.ehs_costcenter_dk AS cost_center
    ON cost_center.externalcode = empjob.costcenter
  JOIN party.ehs_businessunit_dk AS bu
    ON bu.externalcode = empjob.businessunit
  JOIN party.ehs_division_dk AS div
    ON div.externalcode = empjob.division
  JOIN party.ehs_department_dk AS dept
    ON dept.externalcode = empjob.department
)
SELECT
  @rename_ehs_to_acord(@mapping_name, @mapping_file)
FROM base
