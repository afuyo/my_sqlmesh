MODEL (
  name sales_dk.int__product_agreement__quoted__stream,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column activity_ts,
    batch_size 360
  ),
  audits (
    UNIQUE_COMBINATION_OF_COLUMNS_NON_BLOCKING(columns := (ts, product, activity))
  ),
  start '2024-01-01',
  cron '@daily',
  partitioned_by DAY(activity_ts)
);

WITH productagreement_activity AS (
  SELECT
    a._pit_hook__agreement__product_agreement,
    a.product_agreement__policevariantident,
    a.product_agreement__forsident,
    a.product_agreement__komplementerlobenr,
    a.product_agreement__tilgangtype,
    a.product_agreement__produktbetegnelsetype,
    a.produc_agreement__insurancea_agreement_kind,
    a.product_agreement__helarligialtprm,
    a.product_agreement__policebruttobelob,
    a.product_agreement__policenettobelob,
    a.product_agreement__policedekningtype,
    c.agreement_status_change_activity__t1_1, /* a.product_agreement__t1_1, */
    a.product_agreement__record_loaded_at,
    b.event__bag__tosca__agreement_status_change_activity__quoted,
    d.employee__usernav_displayname,
    d.employee__usernav_username,
    d.employee__tegningsagentur,
    ROW_NUMBER() OVER (PARTITION BY FROM_UTF8("_hook__agreement__product_agreement") ORDER BY product_agreement__record_valid_from) AS rn
  FROM sales_dk.int__product_agreement AS a
  INNER JOIN sales_dk.bridge__bag__tosca__product_agreement
    USING (_pit_hook__agreement__product_agreement)
  INNER JOIN sales_dk.events__bag__tosca__agreement_status_change_activity AS b
    USING (_pit_hook__agreement__insurance_agreement)
  INNER JOIN sales_dk.int__agreement_status_change_activity AS c
    USING (_pit_hook__activity__agreement_status_change_activity)
  LEFT JOIN sales_dk.int__employee AS d
    USING (_pit_hook__person__employee)
  WHERE
    1 = 1 AND b.event__bag__tosca__agreement_status_change_activity__quoted = 1
), premium_type AS (
  SELECT
    product_agreement__policevariantident,
    product_agreement__forsident,
    product_agreement__komplementerlobenr,
    product_agreement__tilgangtype,
    product_agreement__produktbetegnelsetype,
    produc_agreement__insurancea_agreement_kind,
    product_agreement__helarligialtprm,
    agreement_status_change_activity__t1_1, /* product_agreement__t1_1, */
    event__bag__tosca__agreement_status_change_activity__quoted,
    employee__usernav_displayname,
    employee__usernav_username,
    employee__tegningsagentur,
    product_agreement__record_loaded_at,
    LISTAGG(
      '{"_pit_hook__agreement__product_agreement":"' || FROM_UTF8(_pit_hook__agreement__product_agreement) || '",' || '"product_agreement__policedekningtype":"' || product_agreement__policedekningtype || '",' || '"product_agreement__policebruttobelob":"' || FORMAT('%.1f', product_agreement__policebruttobelob::DOUBLE) || '",' || '"product_agreement__policebruttobelob":"' || FORMAT('%.1f', product_agreement__policenettobelob::DOUBLE) || '"}',
      ','
    ) WITHIN GROUP (ORDER BY
      produc_agreement__insurancea_agreement_kind) AS feature_json
  FROM productagreement_activity
  WHERE
    rn = 1 /* workaround for prepol duplicates issue */
  GROUP BY
    product_agreement__policevariantident,
    product_agreement__forsident,
    product_agreement__komplementerlobenr,
    product_agreement__tilgangtype,
    product_agreement__produktbetegnelsetype,
    produc_agreement__insurancea_agreement_kind,
    product_agreement__helarligialtprm,
    agreement_status_change_activity__t1_1, /* product_agreement__t1_1, */
    event__bag__tosca__agreement_status_change_activity__quoted,
    employee__usernav_displayname,
    employee__usernav_username,
    employee__tegningsagentur,
    product_agreement__record_loaded_at
), premium_detail AS (
  SELECT
    product_agreement__policevariantident,
    product_agreement__forsident,
    product_agreement__komplementerlobenr,
    product_agreement__tilgangtype,
    product_agreement__produktbetegnelsetype,
    produc_agreement__insurancea_agreement_kind,
    product_agreement__helarligialtprm,
    agreement_status_change_activity__t1_1, /* product_agreement__t1_1, */
    event__bag__tosca__agreement_status_change_activity__quoted,
    employee__usernav_displayname,
    employee__usernav_username,
    employee__tegningsagentur,
    product_agreement__record_loaded_at,
    '[' || feature_json || ']' AS feature_json
  FROM premium_type
), activity_feature_json AS (
  SELECT
    UUID() AS activity_id,
    agreement_status_change_activity__t1_1 AS ts, /* product_agreement__t1_1 AS ts, */
    product_agreement__forsident AS product,
    'quoted' AS activity,
    product_agreement__policevariantident AS anonymous_product_id,
    'null' AS link,
    product_agreement__helarligialtprm AS revenue_impact,
    0 AS activity_occurence,
    CURRENT_TIMESTAMP AS activity_repeated_at, /* just a placeholder */
    JSON_OBJECT(
      'komplementerlobenr': product_agreement__komplementerlobenr,
      'tilgangtype': product_agreement__tilgangtype,
      'produktbetegnelsetype': product_agreement__produktbetegnelsetype,
      'insurance_agreement_kind': produc_agreement__insurancea_agreement_kind,
      'employee_name': employee__usernav_displayname,
      'employee_username': employee__usernav_username,
      'employee_agency': employee__tegningsagentur,
      'premium': feature_json
    ) AS feature_json,
    DATE_PARSE(agreement_status_change_activity__t1_1, '%Y%m%d%H%i%s%f') AS activity_ts
  FROM premium_detail
), final AS (
  SELECT
    activity_id,
    ts,
    activity_ts,
    product,
    activity,
    anonymous_product_id,
    link,
    revenue_impact,
    ROW_NUMBER() OVER (PARTITION BY activity, product ORDER BY activity_ts ASC) AS activity_occurrence,
    LEAD(ts) OVER (PARTITION BY product ORDER BY ts) AS activity_repeated_at,
    feature_json
  FROM activity_feature_json
)
SELECT
  activity_id,
  ts,
  activity_ts,
  product,
  activity,
  anonymous_product_id,
  link,
  revenue_impact,
  activity_occurrence,
  activity_repeated_at,
  feature_json
FROM final
WHERE
  1 = 1 AND activity_ts BETWEEN @start_dt AND @end_dt
