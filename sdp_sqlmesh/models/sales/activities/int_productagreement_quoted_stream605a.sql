MODEL (
  name sales.int_productagreement_quoted_stream605a,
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
)
SELECT
  *
FROM productagreement_activity
