MODEL (
  name commission.int_sales_commission,
  kind FULL
);

SELECT
  policy_nr,
  policy_version_modul_sqn,
  product_code,
  product_sequence,
  stednr,
  object_nr,
  coverage_nr,
  policy_startdate,
  policy_enddate,
  product_startdate,
  product_enddate,
  coverage_startdate,
  coverage_endtdate,
  customer_name,
  customer_type,
  productspecification_name,
  coveragespecification_name,
  premium_amount,
  premium_amountcurrency,
  premium_txmetasourceeventtime,
  premium_txreasonforchange,
  premium_txtypecode,
  coverage_transaksjonsdato,
  product_agentnr1,
  product_agentnr2,
  product_tilgangskode,
  'COVERAGE CREATED AT POLICY CREATION' AS activity
FROM commission.int_sales_commission_obt
WHERE
  policy_startdate >= '2024-07-01'
  AND product_code <> '599'
  AND NOT coverage_nr IN ('020002', '518560', 'BILSAVN', 'AVBRUDD')
  AND NOT policy_nr IN ('3023044', '3518094', '3134218', '3101623', '3135769', '3137909')
  AND premium_txtypecode IN ('10')
  AND product_tilgangskode IN ('2', '6') /* other events?
COVERAGE ADDED FOR EXISTING PRODUCT IN POLICY - no comission
COVERAGE ADDED FOR NEW PRODUCT IN POLICY
*/
