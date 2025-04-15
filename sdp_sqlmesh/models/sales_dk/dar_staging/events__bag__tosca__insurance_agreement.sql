MODEL (
  name sales_dk.events__bag__tosca__insurance_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags event,
  grain (
    _pit_hook__bridge
  ),
  references (_pit_hook__agreement__insurance_agreement, _hook__epoch__date),
  description 'Event viewpoint of bag__tosca__insurance_agreement data',
  column_descriptions (
    peripheral = 'Name of the bag__tosca__insurance_agreement peripheral this event relates to',
    _pit_hook__bridge = 'Unique identifier for this event record',
    _hook__epoch__date = 'Hook to the date the event occurred',
    event__bag__tosca__insurance_agreement_modified = 'Flag indicating a modified event for this bag__tosca__insurance_agreement',
    bridge__record_loaded_at = 'Timestamp when this event record was loaded',
    bridge__record_updated_at = 'Timestamp when this event record was last updated',
    bridge__record_valid_from = 'Timestamp from which this event record is valid',
    bridge__record_valid_to = 'Timestamp until which this event record is valid',
    bridge__is_current_record = 'Flag indicating if this is the current valid version of the event record'
  )
);

WITH cte__bridge AS (
  SELECT
    peripheral,
    _pit_hook__bridge,
    _pit_hook__agreement__insurance_agreement,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    bridge__is_current_record
  FROM sales_dk.bridge__bag__tosca__insurance_agreement
), cte__events AS (
  SELECT
    src._pit_hook__agreement__insurance_agreement,
    CONCAT('epoch__date|', pivot__events.event_date::VARCHAR) AS _hook__epoch__date,
    MAX(CASE WHEN pivot__events.event = 'insurance_agreement__modified_date' THEN 1 END) AS event__bag__tosca__insurance_agreement_modified
  FROM agreement.bag__tosca__insurance_agreement AS src
  CROSS JOIN LATERAL (
    VALUES
      (src.insurance_agreement__modified_date, 'insurance_agreement__modified_date')
  ) AS pivot__events(event_date, event)
  GROUP BY
    src._pit_hook__agreement__insurance_agreement,
    src.insurance_agreement__modified_date,
    pivot__events.event_date
  ORDER BY
    _hook__epoch__date
), final AS (
  SELECT
    cte__bridge.peripheral,
    cte__bridge._pit_hook__agreement__insurance_agreement,
    cte__bridge.bridge__record_loaded_at, /* cte__bridge._hook__agreement__insurance_agreement, */
    cte__bridge.bridge__record_updated_at,
    cte__bridge.bridge__record_valid_from,
    cte__bridge.bridge__record_valid_to,
    cte__bridge.bridge__is_current_record,
    cte__events._hook__epoch__date,
    cte__events.event__bag__tosca__insurance_agreement_modified,
    CONCAT_WS('~', FROM_UTF8(_pit_hook__bridge), _hook__epoch__date::VARCHAR) AS _pit_hook__bridge
  FROM cte__bridge
  LEFT JOIN cte__events
    ON cte__bridge._pit_hook__agreement__insurance_agreement = cte__events._pit_hook__agreement__insurance_agreement
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _hook__epoch__date::VARBINARY,
  event__bag__tosca__insurance_agreement_modified::INTEGER,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM final
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
