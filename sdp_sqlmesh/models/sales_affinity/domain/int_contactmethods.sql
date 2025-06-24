/* This file is manually added by Pernilla Irevång june-25 */
MODEL (
  name sales_affinity.int_contactmethods,
  kind FULL,
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH contactmethod AS (
  SELECT DISTINCT
    contactmethod_id,
    contactmethod_postaladdress_deliveryaddressid,
    contactmethod_TelephoneNumber_TelephoneNumberId,
    contactmethod_TxEmailAddress_EmailAddressId,
    contactmethod_party_preferringpartyid,
    contactmethod_txmetachange,
    contactmethod_txmetasource,
    meta_load_dts
  FROM sdp.party.enr_contactmethod
  WHERE
    contactmethod_txmetachange = 'UpsertReplace'
    AND contactmethod_txmetasource = 'GWAFF'
), telephone AS (
  SELECT DISTINCT
    telephonenumber_id,
    telephonenumber_fullNumber,
    meta_load_dts
  FROM sdp.party.enr_telephonenumber
  WHERE
    telephonenumber_txmetachange = 'UpsertReplace'
    AND telephonenumber_txmetasource = 'GWAFF'
), txemailaddress AS (
  SELECT DISTINCT
    txemailaddress_id,
    txemailaddress_identifier,
    txemailaddress_txmetasource,
    meta_load_dts
  FROM sdp.party.enr_txemailaddress
  WHERE
    txemailaddress_txmetasource = 'GWAFF'
    AND txemailaddress_txmetachange = 'UpsertReplace'
), postaladdress_country AS (
  SELECT DISTINCT
    postaladdress_id,
    postaladdress_unstructuredAddress,
    postaladdress_country_postalcountryid,
    postaladdress_txmetachange,
    postaladdress_txmetasource,
    country_id,
    country_name,
    country_txmetachange,
    meta_load_dts
  FROM sdp.sales_affinity.int_postaladdress_country
)
SELECT
  contactmethod_id,
  contactmethod_postaladdress_deliveryaddressid,
  contactmethod_TelephoneNumber_TelephoneNumberId,
  contactmethod_TxEmailAddress_EmailAddressId,
  contactmethod_party_preferringpartyid,
  contactmethod_txmetachange,
  contactmethod_txmetasource,
  telephonenumber_id,
  telephonenumber_fullNumber,
  txemailaddress_id,
  txemailaddress_identifier,
  txemailaddress_txmetasource,
  postaladdress_id,
  postaladdress_unstructuredAddress,
  postaladdress_country_postalcountryid,
  postaladdress_txmetachange,
  postaladdress_txmetasource,
  country_id,
  country_name,
  country_txmetachange,
  GREATEST(
    COALESCE(cm.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(t.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(txemailaddress.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6)),
    COALESCE(postaladdress_country.meta_load_dts, '1900-01-01 00:00:00.000'::TIMESTAMP(6))
  ) AS meta_load_dts,
  @generate_invocation_id(sdp.party.enr_contactmethod) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM contactmethod AS cm
LEFT JOIN telephone AS t
  ON cm.contactmethod_TelephoneNumber_TelephoneNumberId = t.telephonenumber_id
LEFT JOIN txemailaddress
  ON cm.contactmethod_TxEmailAddress_EmailAddressId = txemailaddress.txemailaddress_id
LEFT JOIN postaladdress_country
  ON cm.contactmethod_postaladdress_deliveryaddressid = postaladdress_country.postaladdress_id
