MODEL (
  name sales_se.int_productagreement_cancelled_latest_stream,
  kind FULL
);

WITH productagreement_activity /* insuranceagreement_identifier IN ('8950081508') */ AS (
  /* ✅ Extract insurance agreements and determine policy type */
  SELECT
    productagreement_activity.*,
    CASE
      WHEN LAG(productagreement_activity.insuranceagreement_id) OVER (PARTITION BY productagreement_activity.insuranceagreement_identifier ORDER BY productagreement_activity.insuranceagreement_version) IS NULL
      THEN 'New Policy'
      ELSE 'Renewal'
    END AS policy_type
  FROM sales_se.int_productagreement_obt AS productagreement_activity
  WHERE
    productagreement_activity.premiumprovisionspecification_description = 'RP'
    AND insuranceagreementstatus_code = 'Cancelled'
), premium_type AS (
  /* ✅ Aggregate premium details per insurance agreement */
  SELECT
    productagreement_activity.*,
    JSON_OBJECT(
      'premium_id': productagreement_activity.premium_id,
      'premium_type': productagreement_activity.premiumprovisionspecification_name,
      'premium_amountcurrency': productagreement_activity.premium_amountcurrency,
      'premiumprovisionspecification_description': productagreement_activity.premiumprovisionspecification_description,
      'amount': productagreement_activity.premium_amount
    ) AS premium_json
  FROM productagreement_activity
), grouped_premium_type AS (
  /* ✅ Select latest premiums per insurance agreement */
  SELECT
    premium_type.insuranceagreement_identifier,
    MIN(premium_type.insuranceagreement_id) AS insuranceagreement_id,
    MIN(premium_type.premium_txmetasourceeventtime) AS premium_txmetasourcetime
  FROM premium_type
  GROUP BY
    premium_type.insuranceagreement_identifier
), premium_detail AS (
  /* ✅ Join with latest premium data */
  SELECT
    premium_type.*
  FROM premium_type
  INNER JOIN grouped_premium_type
    ON premium_type.insuranceagreement_id = grouped_premium_type.insuranceagreement_id
    AND premium_type.premium_txmetasourceeventtime = grouped_premium_type.premium_txmetasourcetime
    AND premium_type.insuranceagreement_identifier = grouped_premium_type.insuranceagreement_identifier
), premium_by_typename AS (
  /* ✅ Aggregate all premiums into a single row per agreement */
  SELECT
    premium_detail.insuranceagreement_effectiveperiodstart,
    premium_detail.insuranceagreement_effectiveperiodend,
    premium_detail.insuranceagreement_id,
    premium_detail.insuranceagreement_identifier,
    premium_detail.productspecification_description,
    premium_detail.premium_txmetasourceeventtime,
    premium_detail.insuranceagreementstatus_code,
    premium_detail.premiumprovisionspecification_name,
    premium_detail.premiumprovisionspecification_id,
    premium_detail.premiumprovisionspecification_description,
    premium_detail.premium_amountcurrency,
    ARBITRARY(premium_detail.policy_type) AS policy_type, /* ✅ Fix: Aggregate policy_type */
    SUM(premium_detail.premium_amount) AS total_premium_amount, /* ✅ Sum up all premium amounts per agreement */
    '[' /* ✅ Aggregate all `premium_json` into a single JSON array */ || LISTAGG(premium_detail.premium_json, ', ') WITHIN GROUP (ORDER BY
      premium_detail.premiumprovisionspecification_name) || ']' AS premium_details,
    '[' /* ✅ Aggregate coverage details into a JSON array */ || LISTAGG(
      JSON_OBJECT(
        'coverage_id': premium_detail.coverage_id,
        'coverage_name': premium_detail.coverage_name,
        'coveragespecification_productcode': premium_detail.coveragespecification_productcode,
        'coveragespecification_txtypecode': premium_detail.coveragespecification_txtypecode,
        'coveragespecification_name': premium_detail.coveragespecification_name,
        'coveragespecification_id': premium_detail.coveragespecification_id
      ),
      ', '
    ) WITHIN GROUP (ORDER BY
      premium_detail.coverage_name) || ']' AS coverage_details,
    JSON_OBJECT(
      'insuranceagreement_version': ARBITRARY(premium_detail.insuranceagreement_version),
      'insuranceagreement_issuedatetime': ARBITRARY(premium_detail.insuranceagreement_issuedatetime),
      'insuranceagreement_originalinceptiondatetime': ARBITRARY(premium_detail.insuranceagreement_originalinceptiondatetime),
      'insuranceagreement_effectiveperiodstart': ARBITRARY(premium_detail.insuranceagreement_effectiveperiodstart),
      'insuranceagreement_effectiveperiodend': ARBITRARY(premium_detail.insuranceagreement_effectiveperiodend),
      'insuranceagreement_txtypecode': ARBITRARY(premium_detail.insuranceagreement_txtypecode),
      'insuranceagreement_description': ARBITRARY(premium_detail.insuranceagreement_description),
      'structuralcomponent_id': ARBITRARY(premium_detail.structuralcomponent_id),
      'structuralcomponent_identifier': ARBITRARY(premium_detail.structuralcomponent_identifier),
      'structuralcomponent_version': ARBITRARY(premium_detail.structuralcomponent_version),
      'productassociation_id': ARBITRARY(premium_detail.productassociation_id),
      'productspecification_id': ARBITRARY(premium_detail.productspecification_id),
      'productspecification_name': ARBITRARY(premium_detail.productspecification_name),
      'productspecification_productcode': ARBITRARY(premium_detail.productspecification_productcode)
    ) AS additional_details /* ✅ Aggregate all remaining fields into a separate JSON object */
  FROM premium_detail
  GROUP BY
    premium_detail.insuranceagreement_effectiveperiodstart,
    premium_detail.insuranceagreement_effectiveperiodend,
    premium_detail.insuranceagreement_id,
    premium_detail.insuranceagreement_identifier,
    premium_detail.productspecification_description,
    premium_detail.premium_txmetasourceeventtime,
    premium_detail.insuranceagreementstatus_code,
    premium_detail.premiumprovisionspecification_name,
    premium_detail.premiumprovisionspecification_id,
    premium_detail.premiumprovisionspecification_description,
    premium_detail.premium_amountcurrency
), activity_feature_json AS (
  /* ✅ Convert data into a JSON format for final output */
  SELECT
    premium_by_typename.insuranceagreement_id AS activity_id,
    premium_by_typename.premium_txmetasourceeventtime AS ts,
    premium_by_typename.insuranceagreement_identifier AS product,
    'Cancelled' AS activity,
    premium_by_typename.insuranceagreement_id AS anonymous_product_id,
    'null' AS link,
    0 AS activity_occurence,
    CURRENT_TIMESTAMP AS activity_repeated_at,
    JSON_OBJECT(
      'insuranceagreement_id': premium_by_typename.insuranceagreement_id,
      'insuranceagreement_identifier': premium_by_typename.insuranceagreement_identifier,
      'policy_type': premium_by_typename.policy_type,
      'insuranceagreementstatus_code': premium_by_typename.insuranceagreementstatus_code,
      'premium_txmetasourceeventtime': premium_by_typename.premium_txmetasourceeventtime,
      'premiumprovisionspecification_id': premium_by_typename.premiumprovisionspecification_id,
      'premiumprovisionspecification_description': premium_by_typename.premiumprovisionspecification_description,
      'premiumprovisionspecification_name': premium_by_typename.premiumprovisionspecification_name,
      'productspecification_description': premium_by_typename.productspecification_description,
      'premium_details': premium_by_typename.premium_details,
      'coverage_details': premium_by_typename.coverage_details,
      'additional_details': premium_by_typename.additional_details,
      'total_premium_amount': premium_by_typename.total_premium_amount,
      'insuranceagreement_effectiveperiodstart': insuranceagreement_effectiveperiodstart,
      'insuranceagreement_effectiveperiodend': insuranceagreement_effectiveperiodend
    ) AS feature_json /* ✅ Store all fields inside JSON */
  FROM premium_by_typename
), final AS (
  /* ✅ Final dataset for activity tracking */
  SELECT
    activity_id,
    ts,
    product,
    activity,
    anonymous_product_id,
    feature_json,
    CAST(JSON_EXTRACT(feature_json, '$.total_premium_amount') AS DECIMAL) AS revenue_impact, /* ✅ Ensure revenue impact is extracted correctly */
    link
  FROM activity_feature_json
)
SELECT
  *
FROM final
