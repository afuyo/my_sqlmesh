MODEL (
  name sales_dk.events__bag__tosca__agreement_status_change_activity,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags event,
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
  description 'Event viewpoint of bag__tosca__agreement_status_change_activity data',
  column_descriptions (
    peripheral = 'Name of the bag__tosca__agreement_status_change_activity peripheral this event relates to',
    _pit_hook__bridge = 'Unique identifier for this event record',
    _hook__epoch__date = 'Hook to the date the event occurred',
    bridge__record_loaded_at /* replaced by custom events */ /* event__bag__tosca__agreement_status_change_activity_modified = 'Flag indicating a modified event for this bag__tosca__agreement_status_change_activity', */ = 'Timestamp when this event record was loaded',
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
    _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__person__employee,
    _pit_hook__person__seller,
    bridge__record_loaded_at,
    bridge__record_updated_at,
    bridge__record_valid_from,
    bridge__record_valid_to,
    bridge__is_current_record
  FROM sales_dk.bridge__bag__tosca__agreement_status_change_activity
), cte__events AS (
  SELECT
    src._pit_hook__activity__agreement_status_change_activity,
    CONCAT('epoch__date|', pivot__events.event_date::VARCHAR) AS _hook__epoch__date,
    MAX(CASE WHEN pivot__events.event = 'BEDA' THEN 1 END) AS event__bag__tosca__agreement_status_change_activity__quoted,
    MAX(CASE WHEN pivot__events.event = 'TIDA' THEN 1 END) AS event__bag__tosca__agreement_status_change_activity__offered,
    MAX(
      CASE
        WHEN pivot__events.event = 'BSAF'
        OR pivot__events.event = 'BSAÆ'
        OR pivot__events.event = 'BSKA'
        OR pivot__events.event = 'BSKF'
        OR pivot__events.event = 'BSTB'
        OR pivot__events.event = 'BSTI'
        THEN 1
      END
    ) AS event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    MAX(
      CASE
        WHEN pivot__events.event = 'TSUA'
        OR pivot__events.event = 'TSFE'
        OR pivot__events.event = 'TSKA'
        OR pivot__events.event = 'TSMU'
        OR pivot__events.event = 'TSAT'
        OR pivot__events.event = 'TSKI'
        OR pivot__events.event = 'TSVA'
        OR pivot__events.event = 'TSÆN'
        THEN 1
      END
    ) AS event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    MAX(
      CASE
        WHEN pivot__events.event = 'OPSI'
        OR pivot__events.event = 'OPSW'
        OR pivot__events.event = 'OPSM'
        THEN 1
      END
    ) AS event__bag__tosca__agreement_status_change_activity__rejected, /* create rejected events OPSI,OPSW,OPSM */
    MAX(CASE WHEN pivot__events.event = 'WINB' THEN 1 END) AS event__bag__tosca__agreement_status_change_activity__winback /* create winback events WINB */
  FROM agreement.bag__tosca__agreement_status_change_activity AS src
  CROSS JOIN LATERAL (
    VALUES
      (
        src.agreement_status_change_activity__modified_date,
        src.agreement_status_change_activity__aktivitettype
      )
  ) AS pivot__events(event_date, event)
  GROUP BY
    src._pit_hook__activity__agreement_status_change_activity,
    src.agreement_status_change_activity__modified_date,
    pivot__events.event_date
  ORDER BY
    _hook__epoch__date
), final AS (
  SELECT
    cte__bridge.peripheral,
    cte__bridge._pit_hook__activity__agreement_status_change_activity,
    cte__bridge._pit_hook__agreement__insurance_agreement,
    cte__bridge._pit_hook__person__employee,
    cte__bridge._pit_hook__person__seller,
    cte__bridge.bridge__record_loaded_at,
    cte__bridge.bridge__record_updated_at,
    cte__bridge.bridge__record_valid_from,
    cte__bridge.bridge__record_valid_to,
    cte__bridge.bridge__is_current_record,
    _hook__epoch__date,
    event__bag__tosca__agreement_status_change_activity__quoted,
    event__bag__tosca__agreement_status_change_activity__offered,
    event__bag__tosca__agreement_status_change_activity__quote_abandoned,
    event__bag__tosca__agreement_status_change_activity__offer_cancelled,
    event__bag__tosca__agreement_status_change_activity__rejected,
    event__bag__tosca__agreement_status_change_activity__winback,
    CONCAT_WS('~', FROM_UTF8(_pit_hook__bridge), _hook__epoch__date::VARCHAR) AS _pit_hook__bridge
  FROM cte__bridge
  LEFT JOIN cte__events
    ON cte__bridge._pit_hook__activity__agreement_status_change_activity = cte__events._pit_hook__activity__agreement_status_change_activity
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__activity__agreement_status_change_activity::VARBINARY,
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _pit_hook__person__employee::VARBINARY,
  _pit_hook__person__seller::VARBINARY,
  _hook__epoch__date::VARBINARY,
  event__bag__tosca__agreement_status_change_activity__quoted::INTEGER,
  event__bag__tosca__agreement_status_change_activity__offered::INTEGER,
  event__bag__tosca__agreement_status_change_activity__quote_abandoned::INTEGER,
  event__bag__tosca__agreement_status_change_activity__offer_cancelled::INTEGER,
  event__bag__tosca__agreement_status_change_activity__rejected::INTEGER,
  event__bag__tosca__agreement_status_change_activity__winback::INTEGER,
  _pit_hook__bridge::VARBINARY,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM final
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
