MODEL (
  name sales_dk.int__sales_person1,
  kind VIEW,
  tags unified_star_schema,
  description 'Business viewpoint of ehs_sales_person data:',
  column_descriptions (
    person_name__firstname = 'Generated column for usernav_firstname',
    person_name__lastname = 'Generated column for usernav_lastname',
    seller__userid = 'Generated column for usernav_userid',
    seller__username = 'Generated column for usernav_username',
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
