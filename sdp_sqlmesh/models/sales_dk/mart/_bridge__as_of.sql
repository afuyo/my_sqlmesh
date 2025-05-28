MODEL (
  name sales_dk._bridge__as_of3,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__product_agreement,
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__person__employee,
    _hook__epoch__date
  ),
  description 'Unified viewpoint of all event data: Combined timeline of all business events in the Sales DK dataset',
  column_descriptions (
    peripheral = 'Name of the peripheral this record relates to',
    _pit_hook__bridge = 'Unique identifier for this bridge record',
    _hook__epoch__date = 'Hook to the date the event occurred',
    _pit_hook__activity__agreement_status_change_activity /* _pit__hook__person__sales_person = 'Point-in-time hook for person hook', */ = 'Point-in-time hook for agreement_status_change_activity activity',
    _pit_hook__agreement__insurance_agreement /* _pit_hook__agreement__agreement_premium = 'Point-in-time hook for agreement_premium agreement', */ = 'Point-in-time hook for insurance_agreement agreement',
    _pit_hook__agreement__product_agreement = 'Point-in-time hook for product_agreement agreement',
    _pit_hook__person__employee = 'Point-in-time hook for employee person',
    event__bag__tosca__agreement_status_change_activity__quoted /* _pit_hook__person__seller = 'Point-in-time hook for seller person', */ /* event__bag__sf__employee_modified = 'Flag indicating a sf event for bag', */ /* event__bag__tosca__agreement_premium_modified = 'Flag indicating a tosca event for bag', */ = 'Flag indicating a quoted event for agreement_status_change_activity',
    event__bag__tosca__agreement_status_change_activity__offered = 'Flag indicating a offered event for agreement_status_change_activity',
    event__bag__tosca__agreement_status_change_activity__quote_abandoned = 'Flag indicating a quote abandoned event for agreement_status_change_activity',
    event__bag__tosca__insurance_agreement_modified = 'Flag indicating a tosca event for bag',
    event__bag__tosca__product_agreement_modified = 'Flag indicating a tosca event for bag',
    event__sf__ehs_sales_person_modified = 'Flag indicating a ehs_sales_person_modified event for sf',
    bridge__record_loaded_at = 'Timestamp when this record was loaded',
    bridge__record_updated_at = 'Timestamp when this record was last updated',
    bridge__record_valid_from = 'Timestamp from which this record is valid',
    bridge__record_valid_to = 'Timestamp until which this record is valid',
    bridge__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

WITH cte__bridge_employee /* AND  FROM_UTF8("_pit_hook__person__employee") = 'person__employee__sf|SKAPVHW~epoch__valid_from|1970-01-01 00:00:00.000000' */ AS (
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    _pit_hook__person__employee,
    NULL AS _pit_hook__activity__agreement_status_change_activity,
    NULL AS _pit_hook__agreement__insurance_agreement,
    NULL AS _pit_hook__agreement__product_agreement,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    NULL AS event__bag__tosca__insurance_agreement_modified,
    event__bag__sf__employee_modified,
    NULL AS event__bag__tosca__agreement_status_change_activity__quoted,
    NULL AS event__bag__tosca__agreement_status_change_activity__offered,
    NULL AS event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    NULL AS event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    NULL AS event__bag__tosca__agreement_status_change_activity__rejected,
    NULL AS event__bag__tosca__agreement_status_change_activity__winback
  FROM sales_dk.events__bag__sf__employee
  WHERE
    1 = 1
), cte__bridge_insurance_agreement /* AND FROM_UTF8(_pit_hook__agreement__insurance_agreement) = 'agreement__insurance_agreement__tosca|~15961573558407436178~PREP~epoch__valid_from|20230627133125613120' */ AS (
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    NULL AS _pit_hook__person__employee,
    NULL AS _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    NULL AS _pit_hook__agreement__product_agreement,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    event__bag__tosca__insurance_agreement_modified,
    NULL AS event__bag__sf__employee_modified,
    NULL AS event__bag__tosca__agreement_status_change_activity__quoted,
    NULL AS event__bag__tosca__agreement_status_change_activity__offered,
    NULL AS event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    NULL AS event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    NULL AS event__bag__tosca__agreement_status_change_activity__rejected,
    NULL AS event__bag__tosca__agreement_status_change_activity__winback
  FROM sales_dk.events__bag__tosca__insurance_agreement
  WHERE
    1 = 1
), cte__bridge__agreement_status_change_activity /* AND FROM_UTF8("_pit_hook__activity__agreement_status_change_activity") = 'activity__agreement_status_change_activity__tosca|15961574136172737426~epoch__valid_from|1970-01-01 0' */ AS (
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    _pit_hook__person__employee,
    _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    NULL AS _pit_hook__agreement__product_agreement,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    NULL AS event__bag__tosca__insurance_agreement_modified,
    NULL AS event__bag__sf__employee_modified,
    event__bag__tosca__agreement_status_change_activity__quoted,
    event__bag__tosca__agreement_status_change_activity__offered,
    event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    event__bag__tosca__agreement_status_change_activity__rejected,
    event__bag__tosca__agreement_status_change_activity__winback
  FROM sales_dk.events__bag__tosca__agreement_status_change_activity
  WHERE
    1 = 1
), cte__bridge__product_agreement /* AND  FROM_UTF8(_pit_hook__agreement__product_agreement) = 'agreement__product_agreement__tosca|~H5PK~15961573558407436178~PREP~epoch__valid_from|2023-06-27 13:31:25.613000' */ AS (
  SELECT
    peripheral,
    NULL AS _hook__epoch__date,
    _pit_hook__bridge,
    NULL AS _pit_hook__person__employee,
    NULL AS _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__agreement__product_agreement,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    NULL AS event__bag__tosca__insurance_agreement_modified, /* event_product agreement ??? events is missig insurance_agreement */
    NULL AS event__bag__sf__employee_modified,
    NULL AS event__bag__tosca__agreement_status_change_activity__quoted,
    NULL AS event__bag__tosca__agreement_status_change_activity__offered,
    NULL AS event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    NULL AS event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    NULL AS event__bag__tosca__agreement_status_change_activity__rejected,
    NULL AS event__bag__tosca__agreement_status_change_activity__winback
  FROM sales_dk.bridge__bag__tosca__product_agreement
  /* events is missig insurance_agreement */
  WHERE
    1 = 1
), cte__bridge_union AS (
  SELECT
    *
  FROM cte__bridge_employee
  UNION ALL
  SELECT
    *
  FROM cte__bridge_insurance_agreement
  UNION ALL
  SELECT
    *
  FROM cte__bridge__agreement_status_change_activity
  UNION ALL
  SELECT
    *
  FROM cte__bridge__product_agreement
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__person__employee::VARBINARY,
  _pit_hook__activity__agreement_status_change_activity /* _pit__hook__person__sales_person::VARBINARY, */::VARBINARY,
  _pit_hook__agreement__insurance_agreement /* _pit_hook__agreement__agreement_premium::VARBINARY, */::VARBINARY,
  _pit_hook__agreement__product_agreement::VARBINARY,
  _hook__epoch__date /* _pit_hook__agreement__product_agreement::VARBINARY, */ /* _pit_hook__person__agreement_holder::VARBINARY, */ /* _pit_hook__person__seller::VARBINARY, */::VARBINARY,
  event__bag__sf__employee_modified::INTEGER,
  event__bag__tosca__insurance_agreement_modified /* event__bag__tosca__agreement_holder_modified::INT, */ /* event__bag__tosca__agreement_premium_modified::INT, */ /* event__bag__tosca__agreement_status_change_activity_modified::INT, */::INTEGER,
  event__bag__tosca__agreement_status_change_activity__quoted /* event__bag__tosca__product_agreement_modified::INT, */ /* event__sf__ehs_sales_person_modified::INT, */::INTEGER,
  event__bag__tosca__agreement_status_change_activity__offered::INTEGER,
  event__bag__tosca__agreement_status_change_activity__quote_abandoned::INTEGER,
  event__bag__tosca__agreement_status_change_activity__offer_cancelled::INTEGER,
  event__bag__tosca__agreement_status_change_activity__rejected::INTEGER,
  event__bag__tosca__agreement_status_change_activity__winback::INTEGER,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_union
