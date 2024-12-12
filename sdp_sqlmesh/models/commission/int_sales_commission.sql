MODEL (
  name commission.int_sales_commission,
  kind FULL
);

SELECT
  policy_nr,
  policy_version_modul_sqn,
  customer_name,
  customer_type,
  policy_startdate,
  policy_enddate,
  product_code,
  product_sequence,
  product_startdate,
  product_enddate,
  productspecification_name,
  stednr,
  object_nr,
  coverage_nr,
  coverage_startdate,
  coverage_endtdate,
  premium_amount,
  premium_amountcurrency,
  premium_effectiveperiodstart,
  premium_effectiveperiodend,
  premium_txmetasourceeventtime,
  premium_txreasonforchange,
  premium_txtypecode,
  coverage_transaksjonsdato,
  coverage_avgangsaarsak,
  product_agentnr1,
  product_agentnr2,
  product_tilgangskode,
  product_avgangsaarsak,
  'COVERAGE CREATED' AS activity
FROM commission.int_sales_commission_obt
WHERE
  premium_txtypecode = '10' AND product_code <> '599'
