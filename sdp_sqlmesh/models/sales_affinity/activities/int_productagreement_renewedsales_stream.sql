MODEL (
  name sales_affinity.int_productagreement_renewedsales_stream,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column meta_load_dts,
    batch_size 360
  ),
  audits (
    UNIQUE_COMBINATION_OF_COLUMNS_NON_BLOCKING(columns := (ts, product, activity))
  ),
  start '2023-01-01',
  cron '@daily',
  partitioned_by DAY(meta_load_dts)
);

WITH productagreement_activity /* AND productagreement_activity.covprem_premium_amount >= 0 */ AS (
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.insuranceagreement_txmetasourcekey,
    productagreement_activity.insuranceagreement_typename,
    productagreement_activity.policyterm_insuranceagreement_effectiveperiodend,
    productagreement_activity.policyterm_insuranceagreement_effectiveperiodstart,
    productagreement_activity.policyterm_insuranceagreement_typename,
    productagreement_activity.policyterm_insuranceagreement_version,
    productagreement_activity.policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
    productagreement_activity.policyperiod_insuranceagreement_creationdatetime,
    productagreement_activity.policyperiod_insuranceagreement_effectiveperiodend,
    productagreement_activity.policyperiod_insuranceagreement_effectiveperiodstart,
    productagreement_activity.policyperiod_insuranceagreement_id,
    productagreement_activity.policyperiod_insuranceagreement_identifier,
    productagreement_activity.policyperiod_insuranceagreement_renewalindicator,
    productagreement_activity.policyperiod_insuranceagreement_typename,
    productagreement_activity.policyperiod_insuranceagreement_version,
    productagreement_activity.policyperiod_insuranceagreement_salesdate,
    productagreement_activity.policyperiod_insuranceagreement_paymenttype,
    productagreement_activity.insuranceagreementstatus_id,
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.insuranceagreementstatus_creationdatetime,
    productagreement_activity.insuranceagreementstatus_effectivedatetime,
    productagreement_activity.insuranceagreementstatus_name,
    productagreement_activity.insuranceagreementstatus_reason,
    productagreement_activity.insuranceagreementstatus_txmetasourceeventtime,
    productagreement_activity.structuralcomponent_identifier,
    productagreement_activity.structuralcomponent_name,
    productagreement_activity.structuralcomponent_txtypecode,
    productagreement_activity.coverage_id,
    productagreement_activity.coverage_creationdatetime,
    productagreement_activity.coverage_identifier,
    productagreement_activity.coverage_txmetasourceeventtime,
    productagreement_activity.coverage_txtypecode,
    productagreement_activity.policyperiod_insuranceagreement_clientpremium,
    productagreement_activity.covprem_premiumprovisionspecification_name,
    productagreement_activity.covprem_premium_id,
    productagreement_activity.covprem_premium_amount,
    productagreement_activity.covprem_premium_amountcurrency,
    productagreement_activity.covprem_premium_creationdatetime,
    productagreement_activity.covprem_premium_description,
    productagreement_activity.covprem_premium_txmetasourceeventtime,
    productagreement_activity.covprem_premium_txmetasourcekey,
    productagreement_activity.coveragespecification_name,
    productagreement_activity.coveragespecification_productcode,
    productagreement_activity.coveragespecification_txtypecode,
    productagreement_activity.product_productspecification_marketableperiodend,
    productagreement_activity.product_productspecification_marketableperiodstart,
    productagreement_activity.product_productspecification_name,
    productagreement_activity.product_productspecification_productcode,
    productagreement_activity.product_productspecification_txtypecode,
    productagreement_activity.product_productspecification_version,
    productagreement_activity.productgroup_productspecification_kindofelementname,
    productagreement_activity.productgroup_productspecification_name,
    productagreement_activity.category_name,
    productagreement_activity.manufactureditem_brandname,
    productagreement_activity.manufactureditem_name,
    productagreement_activity.seller_partyname_fullname,
    productagreement_activity.seller_country_name,
    productagreement_activity.organization_partyname_id,
    productagreement_activity.organization_parentorg_partyname_id,
    productagreement_activity.organization_partyroleinagreement_partyroleinagreementkind,
    productagreement_activity.organization_partyname_fullname,
    productagreement_activity.organization_parentorganization_partyroleinrelationshipkind,
    productagreement_activity.organization_parentorg_partyname_fullname,
    productagreement_activity.organization_parentorg_tier,
    productagreement_activity.organization_parentorg_parentorganization_ext,
    productagreement_activity.uwcompany_partyroleinagreement_partyroleinagreementkind,
    productagreement_activity.uwcompany_partyname_fullname,
    productagreement_activity.meta_load_dts
  FROM sales_affinity.int_productagreement_obt AS productagreement_activity
  WHERE
    productagreement_activity.insuranceagreementstatus_code = 'In Force'
    AND productagreement_activity.policyperiod_insuranceagreement_effectiveperiodstart < productagreement_activity.policyperiod_insuranceagreement_effectiveperiodend
    AND productagreement_activity.insuranceagreementstatus_name = 'Renewal'
    AND (
      covprem_premium_id IS NULL
      OR covprem_premiumprovisionspecification_name = 'Risk Premium'
    )
), activity_feature_json AS (
  SELECT
    COALESCE(premium_detail.policyperiod_insuranceagreement_id, 'BUG i DATAT') AS activity_id,
    premium_detail.policyperiod_insuranceagreement_salesdate AS ts, /* premium_type.meta_load_dts-->  DENNA ANVÄNDS I sales?? */
    meta_load_dts,
    premium_detail.insuranceagreementstatus_txmetasourceeventtime AS product,
    'Renewed Sales' AS activity,
    premium_detail.insuranceagreement_id AS anonymous_product_id,
    'null' AS link,
    0 AS activity_occurence,
    CURRENT_TIMESTAMP AS activity_repeated_at,
    JSON_OBJECT(
      'insuranceagreement_id': insuranceagreement_id,
      'insuranceagreement_identifier': insuranceagreement_identifier,
      'insuranceagreement_txmetasourcekey': insuranceagreement_txmetasourcekey,
      'insuranceagreement_typename': insuranceagreement_typename,
      'policyterm_insuranceagreement_effectiveperiodend': policyterm_insuranceagreement_effectiveperiodend,
      'policyterm_insuranceagreement_effectiveperiodstart': policyterm_insuranceagreement_effectiveperiodstart,
      'policyterm_insuranceagreement_typename': policyterm_insuranceagreement_typename,
      'policyterm_insuranceagreement_version': policyterm_insuranceagreement_version,
      'policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid': policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid,
      'policyperiod_insuranceagreement_creationdatetime': policyperiod_insuranceagreement_creationdatetime,
      'policyperiod_insuranceagreement_effectiveperiodend': policyperiod_insuranceagreement_effectiveperiodend,
      'policyperiod_insuranceagreement_effectiveperiodstart': policyperiod_insuranceagreement_effectiveperiodstart,
      'policyperiod_insuranceagreement_identifier': policyperiod_insuranceagreement_identifier,
      'policyperiod_insuranceagreement_renewalindicator': policyperiod_insuranceagreement_renewalindicator,
      'policyperiod_insuranceagreement_typename': policyperiod_insuranceagreement_typename,
      'policyperiod_insuranceagreement_version': policyperiod_insuranceagreement_version,
      'policyperiod_insuranceagreement_salesdate': policyperiod_insuranceagreement_salesdate,
      'policyperiod_insuranceagreement_paymenttype': policyperiod_insuranceagreement_paymenttype,
      'insuranceagreementstatus_id': insuranceagreementstatus_id,
      'insuranceagreementstatus_code': insuranceagreementstatus_code,
      'insuranceagreementstatus_creationdatetime': insuranceagreementstatus_creationdatetime,
      'insuranceagreementstatus_effectivedatetime': insuranceagreementstatus_effectivedatetime,
      'insuranceagreementstatus_name': insuranceagreementstatus_name,
      'insuranceagreementstatus_reason': insuranceagreementstatus_reason,
      'insuranceagreementstatus_txmetasourceeventtime': insuranceagreementstatus_txmetasourceeventtime,
      'structuralcomponent_identifier': structuralcomponent_identifier,
      'structuralcomponent_name': structuralcomponent_name,
      'structuralcomponent_txtypecode': structuralcomponent_txtypecode,
      'coverage_id': coverage_id,
      'coverage_creationdatetime': coverage_creationdatetime,
      'coverage_identifier': coverage_identifier,
      'coverage_txmetasourceeventtime': coverage_txmetasourceeventtime,
      'coverage_txtypecode': coverage_txtypecode,
      'policyperiod_insuranceagreement_clientpremium': policyperiod_insuranceagreement_clientpremium,
      'covprem_premium_id': covprem_premium_id,
      'covprem_premium_type': covprem_premiumprovisionspecification_name,
      'covprem_premium_amountcurrency': covprem_premium_amountcurrency,
      'covprem_premium_description': covprem_premium_description,
      'covprem_premium_creationdatetime': covprem_premium_creationdatetime,
      'covprem_premium_txmetasourceeventtime': covprem_premium_txmetasourceeventtime,
      'covprem_premium_txmetasourcekey': covprem_premium_txmetasourcekey,
      'coveragespecification_name': coveragespecification_name,
      'coveragespecification_productcode': coveragespecification_productcode,
      'coveragespecification_txtypecode': coveragespecification_txtypecode,
      'product_productspecification_marketableperiodend': product_productspecification_marketableperiodend,
      'product_productspecification_marketableperiodstart': product_productspecification_marketableperiodstart,
      'product_productspecification_name': product_productspecification_name,
      'product_productspecification_productcode': product_productspecification_productcode,
      'product_productspecification_txtypecode': product_productspecification_txtypecode,
      'product_productspecification_version': product_productspecification_version,
      'productgroup_productspecification_kindofelementname': productgroup_productspecification_kindofelementname,
      'productgroup_productspecification_name': productgroup_productspecification_name,
      'category_name': category_name,
      'organization_partyname_id': organization_partyname_id,
      'organization_parentorg_partyname_id': organization_parentorg_partyname_id,
      'manufactureditem_brandname': manufactureditem_brandname,
      'manufactureditem_name': manufactureditem_name,
      'seller_partyname_fullname': seller_partyname_fullname,
      'seller_country_name': seller_country_name,
      'organization_partyroleinagreement_partyroleinagreementkind': organization_partyroleinagreement_partyroleinagreementkind,
      'organization_partyname_fullname': organization_partyname_fullname,
      'organization_parentorganization_partyroleinrelationshipkind': organization_parentorganization_partyroleinrelationshipkind,
      'organization_parentorg_partyname_fullname': organization_parentorg_partyname_fullname,
      'organization_parentorg_tier': organization_parentorg_tier,
      'organization_parentorg_parentorganization_ext': organization_parentorg_parentorganization_ext,
      'uwcompany_partyroleinagreement_partyroleinagreementkind': uwcompany_partyroleinagreement_partyroleinagreementkind,
      'uwcompany_partyname_fullname': uwcompany_partyname_fullname,
      'meta_load_dts': meta_load_dts
    ) AS feature_json
  FROM productagreement_activity AS premium_detail
), final AS (
  SELECT
    activity_id,
    ts,
    activity_feature_json.meta_load_dts,
    product,
    activity,
    anonymous_product_id,
    feature_json,
    productagreement_activity.covprem_premium_amount AS revenue_impact,
    link,
    ROW_NUMBER() OVER (PARTITION BY activity, product ORDER BY ts ASC) AS activity_occurrence,
    LEAD(ts) OVER (PARTITION BY product ORDER BY ts) AS activity_repeated_at
  FROM activity_feature_json
  LEFT JOIN productagreement_activity
    ON activity_feature_json.activity_id = productagreement_activity.policyperiod_insuranceagreement_id
)
SELECT
  *
FROM final
WHERE
  meta_load_dts BETWEEN @start_dt AND @end_dt
