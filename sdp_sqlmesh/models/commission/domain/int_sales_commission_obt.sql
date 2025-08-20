MODEL (
  name commission.int_sales_commission_obt,
  kind FULL,
  audits (
    DATA_FRESHNESS(column := premium_txmetasourceeventtime, threshold := '5')
  )
);

WITH structural_component_object AS (
  SELECT
    structuralcomponent_id,
    structuralcomponent_structuralcomponent_includingagreementbaseid,
    structuralcomponent_identifier
  FROM agreement.enr_structuralcomponent
  WHERE
    structuralcomponent_typename = 'OBJECT'
    AND structuralcomponent_txmetachange <> 'Delete'
    AND structuralcomponent_txmetasource = 'PMS'
), structural_component_location AS (
  SELECT
    structuralcomponent_id,
    structuralcomponent_identifier
  FROM agreement.enr_structuralcomponent
  WHERE
    structuralcomponent_typename = 'PRODUCT AGREEMENT LOCATION'
    AND structuralcomponent_txmetachange <> 'Delete'
    AND structuralcomponent_txmetasource = 'PMS'
), coverage_pms AS (
  SELECT
    coverage_id,
    coverage_identifier,
    coverage_structuralcomponent_includingagreementbaseid,
    coverage_name,
    coverage_effectiveperiodstart,
    coverage_effectiveperiodend
  FROM agreement.enr_coverage
  WHERE
    coverage_coveragekind = 'Coverage'
    AND coverage_txmetachange <> 'Delete'
    AND coverage_txmetasource = 'PMS'
), coverage_specification_pms AS (
  SELECT
    coveragespecification_id,
    coveragespecification_name,
    coveragespecification_productcode AS coveragespecification_identifier,
    SPLIT_PART(SPLIT_PART(coveragespecification_id, ':', 2), '|', 1) AS coveragespecification_product_code
  FROM agreement.enr_coveragespecification
  WHERE
    (
      coveragespecification_txmetasource = 'PMS'
    )
    AND coveragespecification_coveragespecificationkind = 'Coverage Specification'
    AND coveragespecification_txmetachange <> 'Delete'
), product_specification_pms AS (
  SELECT
    productspecification_id,
    productspecification_name,
    productspecification_productcode
  FROM agreement.enr_productspecification
  WHERE
    productspecification_txmetasource = 'PMS'
    AND productspecification_typename = 'PRODUKTNR'
    AND productspecification_txmetachange <> 'Delete'
), premium_txn AS (
  SELECT
    premium_amount,
    premium_amountcurrency,
    premium_calculationbasisamount,
    premium_effectiveperiodstart,
    premium_effectiveperiodend,
    premium_txmetasourceeventtime,
    premium_txreasonforchange,
    premium_txtypecode,
    premium_premium_comprisedfinancialprovisionid
  FROM finance.enr_premium AS premium
  WHERE
    premium_premiumprovisionspecification_isbasedonspecificationid = 'Common:Tryg:PremiumStatistic:CurrencyCode:NOK'
    AND premium_txmetachange <> 'Delete'
    AND premium_txmetasource = 'PMS'
)
SELECT
  insurance_agreement_versioned_pms.versioned_insuranceagreement_identifier AS policy_nr,
  insurance_agreement_versioned_pms.versioned_insuranceagreement_version AS policy_version_modul_sqn,
  insurance_agreement_versioned_pms.versioned_insuranceagreement_name AS customer_name,
  insurance_agreement_versioned_pms.partyname_partynamekind AS customer_type,
  insurance_agreement_versioned_pms.partyname_id AS customer_id,
  insurance_agreement_versioned_pms.versioned_insuranceagreement_effectiveperiodstart AS policy_startdate,
  insurance_agreement_versioned_pms.versioned_insuranceagreement_effectiveperiodend AS policy_enddate,
  insurance_agreement_versioned_pms.productagreement_insuranceagreement_identifier AS product_code,
  insurance_agreement_versioned_pms.productagreement_insuranceagreement_version AS product_sequence,
  insurance_agreement_versioned_pms.productagreement_insuranceagreement_effectiveperiodstart AS product_startdate,
  insurance_agreement_versioned_pms.productagreement_insuranceagreement_effectiveperiodend AS product_enddate,
  product_specification_pms.productspecification_name,
  structural_component_location.structuralcomponent_identifier AS stednr,
  structural_component_object.structuralcomponent_identifier AS object_nr,
  coverage_pms.coverage_identifier AS coverage_nr,
  coverage_specification_pms.coveragespecification_name,
  coverage_pms.coverage_effectiveperiodstart AS coverage_startdate,
  coverage_pms.coverage_effectiveperiodend AS coverage_endtdate,
  premium_txn.premium_amount,
  premium_txn.premium_amountcurrency,
  premium_txn.premium_calculationbasisamount,
  premium_txn.premium_effectiveperiodstart,
  premium_txn.premium_effectiveperiodend,
  premium_txn.premium_txmetasourceeventtime,
  premium_txn.premium_txreasonforchange,
  premium_txn.premium_txtypecode,
  ehs_PMS_SF_TS_PIF_43XX_DEKNING_type1.transaksjonsdato AS coverage_transaksjonsdato,
  ehs_PMS_SF_TS_PIF_43XX_DEKNING_type1.avgangsaarsak AS coverage_avgangsaarsak,
  ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.agentnr1 AS product_agentnr1,
  ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.agentnr2 AS product_agentnr2,
  ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.tilgangskode AS product_tilgangskode,
  ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.avgangsaarsak AS product_avgangsaarsak,
  ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.justeringsprosent::DOUBLE AS product_justeringsprosent,
  int_sn_discount_available.product_discountavailable AS product_discountavailable
FROM commission.int_insuranceagreement_versioned_pms AS insurance_agreement_versioned_pms
LEFT JOIN product_specification_pms
  ON insurance_agreement_versioned_pms.productagreement_insuranceagreement_identifier = product_specification_pms.productspecification_productcode
LEFT JOIN structural_component_object
  ON insurance_agreement_versioned_pms.productagreement_insuranceagreement_id = structural_component_object.structuralcomponent_structuralcomponent_includingagreementbaseid
LEFT JOIN structural_component_location
  ON insurance_agreement_versioned_pms.productagreement_insuranceagreement_id = structural_component_location.structuralcomponent_id
LEFT JOIN coverage_pms
  ON coverage_pms.coverage_structuralcomponent_includingagreementbaseid = structural_component_object.structuralcomponent_id
LEFT JOIN agreement.ehs_PMS_SF_TS_PIF_43XX_DEKNING_type1 AS ehs_PMS_SF_TS_PIF_43XX_DEKNING_type1
  ON ehs_PMS_SF_TS_PIF_43XX_DEKNING_type1.id = coverage_pms.coverage_id
LEFT JOIN agreement.ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1 AS ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1
  ON ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.id = insurance_agreement_versioned_pms.productagreement_insuranceagreement_id
LEFT JOIN coverage_specification_pms
  ON coverage_specification_pms.coveragespecification_identifier = coverage_pms.coverage_identifier
  AND insurance_agreement_versioned_pms.productagreement_insuranceagreement_identifier = coverage_specification_pms.coveragespecification_product_code
LEFT JOIN premium_txn
  ON premium_txn.premium_premium_comprisedfinancialprovisionid = coverage_pms.coverage_id
LEFT JOIN commission.int_sn_discount_available AS int_sn_discount_available
  ON int_sn_discount_available.versioned_insuranceagreement_identifier = insurance_agreement_versioned_pms.versioned_insuranceagreement_identifier
  AND int_sn_discount_available.versioned_insuranceagreement_version = insurance_agreement_versioned_pms.versioned_insuranceagreement_version
  AND int_sn_discount_available.productagreement_insuranceagreement_version = insurance_agreement_versioned_pms.productagreement_insuranceagreement_version
  AND int_sn_discount_available.productagreement_insuranceagreement_identifier = insurance_agreement_versioned_pms.productagreement_insuranceagreement_identifier
  AND int_sn_discount_available.productagreement_insuranceagreement_version = insurance_agreement_versioned_pms.productagreement_insuranceagreement_identifier
  AND int_sn_discount_available.party_identifier_agent = ehs_PMS_SF_TS_PIF_43RX_PRODUKT_type1.agentnr1
WHERE
  insurance_agreement_versioned_pms.versioned_insuranceagreement_effectiveperiodstart >= '2022-07-01'
