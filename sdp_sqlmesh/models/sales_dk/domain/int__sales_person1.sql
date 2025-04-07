MODEL (
  name sales_dk.int__sales_person1,
  kind VIEW,
  tags unified_star_schema,
  description 'Business viewpoint of ehs_sales_person data:',
  column_descriptions (
    sales_person__managerid = 'Generated column for managerid',
    sales_person__tegningsagentur = 'Generated column for tegningsagentur',
    sales_person__usernav_firstname = 'Generated column for usernav_firstname',
    sales_person__usernav_lastname = 'Generated column for usernav_lastname',
    sales_person__usernav_userid = 'Generated column for usernav_userid',
    sales_person__usernav_username = 'Generated column for usernav_username',
    sales_person__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

@DEF(mapping_name, bag__sf__sales_person_to_int_sales_person1);

@DEF(mapping_file, "sdp_sqlmesh/models/sales_dk/dataobjectmappings.yaml");

WITH mapping AS (
  SELECT
    @rename_ehs_to_acord(@mapping_name, @mapping_file)
  FROM agreement.bag__sf__sales_person
  WHERE
    1 = 1 AND sales_person__is_current_record
), final AS (
  SELECT
    *
  FROM mapping
)
SELECT
  *
FROM final
