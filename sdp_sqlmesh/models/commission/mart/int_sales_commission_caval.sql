MODEL (
  name commission.int_sales_commission_caval,
  kind VIEW,
  audits (
    UNIQUE_COMBINATION_OF_COLUMNS_NON_BLOCKING(columns := (ORDERID, LINENUMBER, SUBLINENUMBER, EVENTTYPEID)),
    NOT_NULL_NON_BLOCKING(
      columns := (
        policy_nr,
        policy_version_modul_sqn,
        customer_name,
        policy_startdate,
        policy_enddate,
        product_code,
        product_sequence,
        productspecification_name,
        stednr,
        object_nr,
        coverage_nr,
        premium_amount,
        premium_txmetasourceeventtime,
        premium_txtypecode,
        product_agentnr1,
        product_tilgangskode
      )
    )
  ),
  column_descriptions (
    initial_txtypecode = 'first transaction code (TK) of the unique key, so as to identify if transaction is in category of new sale or renewal, upsale, for example different rule applies in case of cancellations after new sale, renewal.'
  )
);

SELECT
  CONCAT(policy_nr, policy_version_modul_sqn) AS ORDERID,
  CONCAT(
    premium_txtypecode,
    stednr::INTEGER::VARCHAR,
    product_code,
    product_sequence::INTEGER::VARCHAR,
    object_nr::INTEGER::VARCHAR,
    coverage_nr
  ) AS LINENUMBER,
  REPLACE(SUBSTRING(premium_txmetasourceeventtime, 1, 10), '-', '') AS SUBLINENUMBER,
  'SC-NO-001-001' AS EVENTTYPEID,
  *,
  MIN(premium_txtypecode) OVER (PARTITION BY policy_nr, policy_version_modul_sqn, product_code, product_sequence, stednr, object_nr, coverage_nr) AS initial_txtypecode
FROM commission.int_sales_commission_obt AS obt
JOIN (
  SELECT DISTINCT
    party_identifier
  FROM sdp.commission.int_agentno
  WHERE
    productgroup_lineofbusiness = '18'
) AS agent
  ON obt.product_agentnr1 = agent.party_identifier
WHERE
  policy_startdate >= '2024-01-01'
  AND product_code <> '599'
  AND coverage_nr <> '020002'
  AND product_tilgangskode IN ('2', '6')
  AND NOT (
    product_code = '542' AND coverage_nr = '758501' AND premium_amount IS NULL
  )
  AND NOT (
    product_code = '300' AND coverage_nr = '518560' AND premium_amount IS NULL
  )
  AND NOT (
    policy_nr = '3731206'
    AND product_code = '414'
    AND coverage_nr = '021725'
    AND premium_amount IS NULL
  )
