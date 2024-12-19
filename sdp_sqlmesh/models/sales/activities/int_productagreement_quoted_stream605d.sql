MODEL (
  name sales.int_productagreement_quoted_stream605d,
  kind FULL
);

WITH productagreement_activity AS (
  SELECT
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_productspecification_isbasedonspecificationid,
    productagreement_activity.insuranceagreementstatus_txmetasourceeventtime,
    productagreement_activity.insuranceagreement_effectiveperiodstart,
    productagreement_activity.insuranceagreement_effectiveperiodend,
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity._premium_typename,
    productagreement_activity._premium_txtypecode,
    productagreement_activity._premium_amount,
    productagreement_activity._premium_id,
    COALESCE(
      productagreement_activity._premium_txtypecode,
      productagreement_activity._premium_typename
    ) AS premium_txtypecode,
    productagreement_activity.insuranceagreementstatus_name,
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.insuranceagreement_description,
    productagreement_activity.txagreementadministrativeactivity_description,
    productagreement_activity.txagreementadministrativeactivity_txtypecode,
    productagreement_activity.txagreementadministrativeactivity_typename,
    productagreement_activity.txagreementadministrativeactivity_id,
    productagreement_activity.customer_partyname_fullname,
    productagreement_activity.customer_party_id,
    productagreement_activity.seller_partyname_fullname,
    productagreement_activity.seller_group_id,
    productagreement_activity.meta_load_dts /* as product_ts needs to be calculated see jinja calcluate_data_add_by_version */
  FROM w41.sales.int_product_obt AS productagreement_activity
  WHERE
    productagreement_activity._premium_typename IN ('Policy_Level_Coverage_Net_Premium', 'HELÅRLIG-IALT-PRM')
    AND productagreement_activity.txagreementadministrativeactivity_typename = 'BEDA'
    AND productagreement_activity.insuranceagreement_identifier = '6055003903894'
), premium_type AS (
  SELECT
    productagreement_activity.insuranceagreement_version,
    productagreement_activity.insuranceagreement_productspecification_isbasedonspecificationid,
    productagreement_activity.insuranceagreementstatus_txmetasourceeventtime,
    productagreement_activity.insuranceagreement_effectiveperiodstart,
    productagreement_activity.insuranceagreement_effectiveperiodend,
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txtypecode,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity._premium_typename,
    productagreement_activity.insuranceagreementstatus_name, /* productagreement_activity._premium_txtypecode , */ /* productagreement_activity._premium_amount, */ /* productagreement_activity._premium_id , */
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.insuranceagreement_description,
    productagreement_activity.txagreementadministrativeactivity_description,
    productagreement_activity.txagreementadministrativeactivity_txtypecode,
    productagreement_activity.txagreementadministrativeactivity_typename,
    productagreement_activity.txagreementadministrativeactivity_id,
    productagreement_activity.customer_partyname_fullname,
    productagreement_activity.customer_party_id,
    productagreement_activity.seller_partyname_fullname,
    productagreement_activity.seller_group_id,
    productagreement_activity.meta_load_dts,
    LISTAGG(
      '{"premium_id":"' || _premium_id || '","premium_txtypecode":"' || premium_txtypecode || '","amount":"' || FORMAT('%.1f', _premium_amount) || '"}',
      ','
    ) WITHIN GROUP (ORDER BY
      insuranceagreement_typename) AS feature_json
  FROM productagreement_activity
  GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22 /* really could use group_by(22) macro from dbt */
), premium_detail AS (
  SELECT
    premium_type.insuranceagreement_version,
    premium_type.insuranceagreement_productspecification_isbasedonspecificationid,
    premium_type.insuranceagreementstatus_txmetasourceeventtime,
    premium_type.insuranceagreement_effectiveperiodstart,
    premium_type.insuranceagreement_effectiveperiodend,
    premium_type.insuranceagreement_id,
    premium_type.insuranceagreement_identifier,
    premium_type.insuranceagreement_txtypecode,
    premium_type.insuranceagreement_typename,
    premium_type._premium_typename,
    premium_type.insuranceagreementstatus_name, /* premium_type._premium_txtypecode , */ /* premium_type._premium_amount, */ /* premium_type._premium_id , */
    premium_type.insuranceagreementstatus_code,
    premium_type.insuranceagreement_description,
    premium_type.txagreementadministrativeactivity_description,
    premium_type.txagreementadministrativeactivity_txtypecode,
    premium_type.txagreementadministrativeactivity_typename,
    premium_type.txagreementadministrativeactivity_id,
    premium_type.customer_partyname_fullname,
    premium_type.customer_party_id,
    premium_type.seller_partyname_fullname,
    premium_type.seller_group_id,
    premium_type.meta_load_dts,
    '"premium_detail":[' || feature_json || ']' AS feature_json
  FROM premium_type AS premium_type
), premium_by_typename AS (
  SELECT
    premium_detail.insuranceagreement_version,
    premium_detail.insuranceagreement_productspecification_isbasedonspecificationid,
    premium_detail.insuranceagreementstatus_txmetasourceeventtime,
    premium_detail.insuranceagreement_effectiveperiodstart,
    premium_detail.insuranceagreement_effectiveperiodend,
    premium_detail.insuranceagreement_id,
    premium_detail.insuranceagreement_identifier,
    premium_detail.insuranceagreement_txtypecode,
    premium_detail.insuranceagreement_typename,
    premium_detail.insuranceagreementstatus_name, /* premium_detail._premium_typename, */ /* premium_detail._premium_txtypecode , */ /* premium_detail._premium_amount, */ /* premium_detail._premium_id , */
    premium_detail.insuranceagreementstatus_code,
    premium_detail.insuranceagreement_description,
    premium_detail.txagreementadministrativeactivity_description,
    premium_detail.txagreementadministrativeactivity_txtypecode,
    premium_detail.txagreementadministrativeactivity_typename,
    premium_detail.txagreementadministrativeactivity_id,
    premium_detail.customer_partyname_fullname,
    premium_detail.customer_party_id,
    premium_detail.seller_partyname_fullname,
    premium_detail.seller_group_id,
    premium_detail.meta_load_dts,
    '[' || LISTAGG('{' || feature_json || ',"typeid":"' || _premium_typename || '"}', ',') WITHIN GROUP (ORDER BY
      _premium_typename) || ']' AS feature_json
  FROM premium_detail
  GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21
)
SELECT
  *
FROM premium_by_typename
