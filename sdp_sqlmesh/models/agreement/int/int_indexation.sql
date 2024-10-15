/* # Indexation values for the TOSCA.
Provides index numbers for 2014 and onwards. Base year is not limited to after 2014.

Suppose you want to index insurance sums from table `insurance_sum` in that are in base year `insurance_sum_base_year` and want to have the sum in year `insurance_sum_target_year` (could be timestamp of coverage start date). The code they use is `ABCD` and the type of indexation is `SUM-FAKTOR`.

```sql
SELECT
  insurance_sum.insurance_sum_id,
  insurance_sum.insurance_sum_base_year,
  insurance_sum.insurance_sum_target_year,
  insurance_sum.insurance_sum_value * indexation.index_value AS insurance_sum_indexed_value
FROM insurance_sum
LEFT JOIN agreement.int_indexation AS indexation
  ON insurance_sum.insurance_sum_code = 'ABCD'
  AND insurance_sum.insurance_sum_type = 'SUM-FAKTOR'
  AND indexation.indexation_base_year = insurance_sum.insurance_sum_base_year
  AND indexation.indexation_target_year = insurance_sum.insurance_sum_target_year
```"
*/
MODEL (
  name agreement.int_indexation,
  kind FULL
);

WITH indexation AS (
  SELECT
    SPLIT_PART(SPLIT_PART(attributedatavalue_id, ':', 2), '|', 1) AS code,
    SUBSTRING(SPLIT_PART(SPLIT_PART(attributedatavalue_id, ':', 2), '|', 2), 1, 4)::INTEGER AS year,
    attributedatavalue_datavalue::DOUBLE AS datavalue,
    attributedatavalue_typename AS typename
  FROM agreement.enr_attributedatavalue
  WHERE
    attributedatavalue_txmetasource = 'TOSCA'
    AND attributedatavalue_datavalue <> 'null'
    AND attributedatavalue_datavalue <> ''
    AND attributedatavalue_typename IN ('PRM-FAKTOR', 'SR-FAKTOR', 'SUM-FAKTOR')
)
SELECT
  indexation_base.code::VARCHAR AS indexation_code, /* 4 character identifier for indexation code */
  indexation_base."year"::INTEGER AS indexation_base_year, /* Base year for indexation. Match SUM_SVARER_TIL_AARSTAL or similar. */
  indexation_target_year."year"::INTEGER AS indexation_target_year, /* Year for which indexation is calculated. */
  ROUND(indexation_target_year.datavalue / indexation_base.datavalue, 7)::DOUBLE AS index_value, /* Index value for converting between base year and target year values. */
  indexation_base.typename::VARCHAR AS indexation_typename /* Type of indexation. PRM-FAKTOR, SR-FAKTOR, SUM-FAKTOR. */
FROM indexation AS indexation_base
INNER JOIN indexation AS indexation_target_year
  ON indexation_base.code = indexation_target_year.code
  AND indexation_base.typename = indexation_target_year.typename
WHERE
  indexation_target_year."year" >= 2014
