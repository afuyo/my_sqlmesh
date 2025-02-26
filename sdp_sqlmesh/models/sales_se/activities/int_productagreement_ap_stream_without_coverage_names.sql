MODEL (
  name sales_se.int_productagreement_ap_stream_without_coverage_names,
  kind FULL
);

WITH productagreement_activity AS (
  /* ✅ Extract insurance agreements */
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.productspecification_description,
    productagreement_activity.premium_txmetasourceeventtime,
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.premiumprovisionspecification_name,
    productagreement_activity.premiumprovisionspecification_id,
    productagreement_activity.premiumprovisionspecification_description,
    productagreement_activity.premium_amountcurrency,
    productagreement_activity.premium_amount,
    productagreement_activity.premium_id
  FROM sales_se.int_productagreement_obt AS productagreement_activity
  WHERE
    productagreement_activity.insuranceagreementstatus_code = 'In Force'
    AND /* AND insuranceagreement_identifier IN ('8950081508') */ productagreement_activity.premiumprovisionspecification_description = 'AP'
), premium_type AS (
  /* ✅ Aggregate premium details per insurance agreement */
  SELECT
    productagreement_activity.insuranceagreement_id,
    productagreement_activity.insuranceagreement_identifier,
    productagreement_activity.productspecification_description,
    productagreement_activity.premium_txmetasourceeventtime,
    productagreement_activity.insuranceagreementstatus_code,
    productagreement_activity.premiumprovisionspecification_name,
    productagreement_activity.premiumprovisionspecification_id,
    productagreement_activity.premiumprovisionspecification_description,
    productagreement_activity.premium_amountcurrency,
    productagreement_activity.premium_amount,
    JSON_OBJECT(
      'premium_id': productagreement_activity.premium_id,
      'premium_type': productagreement_activity.premiumprovisionspecification_name,
      'premium_amountcurrency': productagreement_activity.premium_amountcurrency,
      'premiumprovisionspecification_description': productagreement_activity.premiumprovisionspecification_description,
      'amount': productagreement_activity.premium_amount
    ) AS premium_json /* ✅ Ensure JSON includes all required fields */
  FROM productagreement_activity
), grouped_premium_type AS (
  /* ✅ Select latest premiums per insurance agreement */
  SELECT
    premium_type.insuranceagreement_identifier,
    MAX(premium_type.insuranceagreement_id) AS insuranceagreement_id,
    MAX(premium_type.premium_txmetasourceeventtime) AS premium_txmetasourcetime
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
  /* ✅ Aggregate all premiums and sum total premium amount per agreement */
  SELECT
    premium_detail.insuranceagreement_id,
    premium_detail.insuranceagreement_identifier,
    premium_detail.productspecification_description,
    premium_detail.premium_txmetasourceeventtime,
    premium_detail.insuranceagreementstatus_code,
    premium_detail.premiumprovisionspecification_name,
    premium_detail.premiumprovisionspecification_id,
    premium_detail.premiumprovisionspecification_description,
    premium_detail.premium_amountcurrency,
    SUM(premium_detail.premium_amount) AS total_premium_amount, /* ✅ Sum all premium amounts per agreement */
    '[' /* ✅ Aggregate all premium JSONs into a single JSON array */ || LISTAGG(premium_detail.premium_json, ', ') WITHIN GROUP (ORDER BY
      premium_detail.premiumprovisionspecification_name) || ']' AS premium_details
  FROM premium_detail
  GROUP BY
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
    'in force' AS activity,
    premium_by_typename.insuranceagreement_id AS anonymous_product_id,
    'null' AS link,
    0 AS activity_occurence,
    CURRENT_TIMESTAMP AS activity_repeated_at,
    JSON_OBJECT(
      'insuranceagreement_id': premium_by_typename.insuranceagreement_id,
      'insuranceagreement_identifier': premium_by_typename.insuranceagreement_identifier,
      'insuranceagreementstatus_code': premium_by_typename.insuranceagreementstatus_code,
      'premium_txmetasourceeventtime': premium_by_typename.premium_txmetasourceeventtime,
      'premiumprovisionspecification_id': premium_by_typename.premiumprovisionspecification_id,
      'premiumprovisionspecification_description': premium_by_typename.premiumprovisionspecification_description,
      'premiumprovisionspecification_name': premium_by_typename.premiumprovisionspecification_name,
      'productspecification_description': premium_by_typename.productspecification_description,
      'premium_details': premium_by_typename.premium_details /* ✅ Aggregated premium details JSON */,
      'total_premium_amount': premium_by_typename.total_premium_amount /* ✅ Summed total premium */
    ) AS feature_json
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
    link,
    ROW_NUMBER() OVER (PARTITION BY activity, product ORDER BY ts ASC) AS activity_occurrence,
    LEAD(ts) OVER (PARTITION BY product ORDER BY ts) AS activity_repeated_at
  FROM activity_feature_json
)
SELECT
  *
FROM final
