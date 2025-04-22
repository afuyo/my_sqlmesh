MODEL (
  name sales_dk._bridge__as_of,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__person__employee,
    _pit_hook__person__seller,
    _hook__epoch__date
  ),
  description 'Unified viewpoint of all event data: Combined timeline of all business events in the Sales DK dataset',
  column_descriptions (
    peripheral = 'Name of the peripheral this record relates to',
    _pit_hook__bridge = 'Unique identifier for this bridge record',
    _hook__epoch__date = 'Hook to the date the event occurred',
    _pit__hook__person__sales_person = 'Point-in-time hook for person hook',
    _pit_hook__activity__agreement_status_change_activity = 'Point-in-time hook for agreement_status_change_activity activity',
    _pit_hook__agreement__agreement_premium = 'Point-in-time hook for agreement_premium agreement',
    _pit_hook__agreement__insurance_agreement = 'Point-in-time hook for insurance_agreement agreement',
    _pit_hook__agreement__product_agreement = 'Point-in-time hook for product_agreement agreement',
    _pit_hook__person__employee = 'Point-in-time hook for employee person',
    _pit_hook__person__seller = 'Point-in-time hook for seller person',
    event__bag__sf__employee_modified = 'Flag indicating a sf event for bag',
    event__bag__tosca__agreement_premium_modified = 'Flag indicating a tosca event for bag',
    event__bag__tosca__agreement_status_change_activity__quoted = 'Flag indicating a quoted event for agreement_status_change_activity',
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

WITH cte__bridge_union AS (
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    event__bag__sf__employee_modified,
    NULL AS event__bag__tosca__agreement_status_change_activity__quoted,
    NULL AS event__bag__tosca__agreement_status_change_activity__offered,
    NULL AS event__bag__tosca__agreement_status_change_activity__quote_abandoned
  FROM sales_dk.events__bag__sf__employee
  WHERE
    FROM_UTF8("_pit_hook__person__employee") = 'person__employee__sf|T01DAAN~epoch__valid_from|1970-01-01 00:00:00.000000'
  UNION ALL
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    event__bag__tosca__insurance_agreement_modified,
    NULL AS event__bag__tosca__agreement_status_change_activity__quoted,
    NULL AS event__bag__tosca__agreement_status_change_activity__offered,
    NULL AS event__bag__tosca__agreement_status_change_activity__quote_abandoned
  FROM sales_dk.events__bag__tosca__insurance_agreement
  WHERE
    FROM_UTF8(_pit_hook__agreement__insurance_agreement) = 'agreement__insurance_agreement__tosca|16029684518803335570~epoch__valid_from|2024-03-12 23:56:42.400000'
  UNION ALL
  SELECT
    peripheral,
    _hook__epoch__date,
    _pit_hook__bridge,
    bridge__is_current_record,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    NULL AS event_modified,
    event__bag__tosca__agreement_status_change_activity__quoted,
    event__bag__tosca__agreement_status_change_activity__offered,
    event__bag__tosca__agreement_status_change_activity__quote_abandoned
  FROM sales_dk.events__bag__tosca__agreement_status_change_activity
  WHERE
    FROM_UTF8("_pit_hook__activity__agreement_status_change_activity") = 'activity__agreement_status_change_activity__tosca|15901693720897386900~epoch__valid_from|1970-01-01 00:00:00.000000'
)
SELECT
  *
FROM cte__bridge_union
