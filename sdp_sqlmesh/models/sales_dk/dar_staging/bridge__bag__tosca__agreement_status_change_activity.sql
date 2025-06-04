MODEL (
  enabled TRUE,
  name sales_dk.bridge__bag__tosca__agreement_status_change_activity,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags bridge,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__activity__agreement_status_change_activity,
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__person__employee,
    _pit_hook__person__seller
  ),
  description 'Bridge viewpoint of agreement_status_change_activity activity data: Generated table for agreement.ehs_tosca_sagstyrakt1',
  column_descriptions (
    _pit_hook__activity__agreement_status_change_activity = 'Point-in-time hook for agreement_status_change_activity activity',
    _pit_hook__agreement__insurance_agreement = 'Point-in-time hook for insurance_agreement agreement',
    _pit_hook__person__employee = 'Point-in-time hook for employee person',
    _pit_hook__person__seller = 'Point-in-time hook for seller person',
    _hook__activity__agreement_status_change_activity = 'Primary hook to agreement_status_change_activity activity',
    peripheral = 'Name of the peripheral this bridge represents',
    _pit_hook__bridge = 'Unified bridge point-in-time hook that combines peripheral and validity period',
    bridge__record_loaded_at = 'Timestamp when this bridge record was loaded',
    bridge__record_updated_at = 'Timestamp when this bridge record was last updated',
    bridge__record_valid_from = 'Timestamp from which this bridge record is valid',
    bridge__record_valid_to = 'Timestamp until which this bridge record is valid',
    bridge__is_current_record = 'Flag indicating if this is the current valid version of the bridge record'
  )
);

WITH cte__bridge AS (
  SELECT
    'bag__tosca__agreement_status_change_activity' AS peripheral,
    _pit_hook__activity__agreement_status_change_activity,
    _hook__activity__agreement_status_change_activity,
    _hook__person__seller,
    _hook__agreement__insurance_agreement,
    agreement_status_change_activity__record_loaded_at AS bridge__record_loaded_at,
    agreement_status_change_activity__record_updated_at AS bridge__record_updated_at,
    agreement_status_change_activity__record_valid_from AS bridge__record_valid_from,
    agreement_status_change_activity__record_valid_to AS bridge__record_valid_to,
    agreement_status_change_activity__is_current_record AS bridge__is_current_record
  FROM agreement.bag__tosca__agreement_status_change_activity
), cte__pit_lookup AS (
  SELECT
    cte__bridge.peripheral,
    cte__bridge._pit_hook__activity__agreement_status_change_activity,
    bridge__bag__sf__employee._pit_hook__person__employee,
    bridge__bag__sf__employee._pit_hook__person__seller,
    bridge__bag__tosca__insurance_agreement._pit_hook__agreement__insurance_agreement,
    cte__bridge._hook__activity__agreement_status_change_activity,
    GREATEST(
      COALESCE(
        cte__bridge.bridge__record_loaded_at,
        bridge__bag__sf__employee.bridge__record_loaded_at,
        bridge__bag__tosca__insurance_agreement.bridge__record_loaded_at
      ),
      COALESCE(
        bridge__bag__sf__employee.bridge__record_loaded_at,
        bridge__bag__tosca__insurance_agreement.bridge__record_loaded_at,
        cte__bridge.bridge__record_loaded_at
      ),
      COALESCE(
        bridge__bag__tosca__insurance_agreement.bridge__record_loaded_at,
        cte__bridge.bridge__record_loaded_at,
        bridge__bag__sf__employee.bridge__record_loaded_at
      )
    ) AS bridge__record_loaded_at,
    GREATEST(
      COALESCE(
        cte__bridge.bridge__record_updated_at,
        bridge__bag__sf__employee.bridge__record_updated_at,
        bridge__bag__tosca__insurance_agreement.bridge__record_updated_at
      ),
      COALESCE(
        bridge__bag__sf__employee.bridge__record_updated_at,
        bridge__bag__tosca__insurance_agreement.bridge__record_updated_at,
        cte__bridge.bridge__record_updated_at
      ),
      COALESCE(
        bridge__bag__tosca__insurance_agreement.bridge__record_updated_at,
        cte__bridge.bridge__record_updated_at,
        bridge__bag__sf__employee.bridge__record_updated_at
      )
    ) AS bridge__record_updated_at,
    GREATEST(
      COALESCE(
        cte__bridge.bridge__record_valid_from,
        bridge__bag__sf__employee.bridge__record_valid_from,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_from
      ),
      COALESCE(
        bridge__bag__sf__employee.bridge__record_valid_from,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_from,
        cte__bridge.bridge__record_valid_from
      ),
      COALESCE(
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_from,
        cte__bridge.bridge__record_valid_from,
        bridge__bag__sf__employee.bridge__record_valid_from
      )
    ) AS bridge__record_valid_from,
    LEAST(
      COALESCE(
        cte__bridge.bridge__record_valid_to,
        bridge__bag__sf__employee.bridge__record_valid_to,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_to
      ),
      COALESCE(
        bridge__bag__sf__employee.bridge__record_valid_to,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_to,
        cte__bridge.bridge__record_valid_to
      ),
      COALESCE(
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_to,
        cte__bridge.bridge__record_valid_to,
        bridge__bag__sf__employee.bridge__record_valid_to
      )
    ) AS bridge__record_valid_to,
    ALL_MATCH(
      FILTER(
        ARRAY[cte__bridge.bridge__is_current_record, bridge__bag__sf__employee.bridge__is_current_record, bridge__bag__tosca__insurance_agreement.bridge__is_current_record],
        x -> NOT x IS NULL
      ),
      x -> x
    ) AS bridge__is_current_record
  FROM cte__bridge
  LEFT JOIN sales_dk.bridge__bag__sf__employee
    ON cte__bridge._hook__person__seller = bridge__bag__sf__employee._hook__person__seller
    AND DATE_TRUNC('SECOND', bridge__bag__sf__employee.bridge__record_valid_from) <= DATE_TRUNC(
      'SECOND',
      GREATEST(
        COALESCE(
          cte__bridge.bridge__record_valid_from,
          bridge__bag__sf__employee.bridge__record_valid_from
        ),
        COALESCE(
          bridge__bag__sf__employee.bridge__record_valid_from,
          cte__bridge.bridge__record_valid_from
        )
      )
    ) /* bridge__record_valid_from */
    AND DATE_TRUNC('SECOND', bridge__bag__sf__employee.bridge__record_valid_to) >= DATE_TRUNC(
      'SECOND',
      LEAST(
        COALESCE(
          cte__bridge.bridge__record_valid_to,
          bridge__bag__sf__employee.bridge__record_valid_to
        ),
        COALESCE(
          bridge__bag__sf__employee.bridge__record_valid_to,
          cte__bridge.bridge__record_valid_to
        )
      )
    ) /* bridge__record_valid_to */
  LEFT JOIN sales_dk.bridge__bag__tosca__insurance_agreement
    ON cte__bridge._hook__agreement__insurance_agreement = bridge__bag__tosca__insurance_agreement._hook__agreement__insurance_agreement
    AND DATE_TRUNC('SECOND', bridge__bag__tosca__insurance_agreement.bridge__record_valid_from) <= DATE_TRUNC(
      'SECOND',
      GREATEST(
        COALESCE(
          cte__bridge.bridge__record_valid_from,
          bridge__bag__tosca__insurance_agreement.bridge__record_valid_from
        ),
        COALESCE(
          bridge__bag__tosca__insurance_agreement.bridge__record_valid_from,
          cte__bridge.bridge__record_valid_from
        )
      )
    ) /* bridge__record_valid_from */
    AND DATE_TRUNC('SECOND', bridge__bag__tosca__insurance_agreement.bridge__record_valid_to) >= DATE_TRUNC(
      'SECOND',
      LEAST(
        COALESCE(
          cte__bridge.bridge__record_valid_to,
          bridge__bag__tosca__insurance_agreement.bridge__record_valid_to
        ),
        COALESCE(
          bridge__bag__tosca__insurance_agreement.bridge__record_valid_to,
          cte__bridge.bridge__record_valid_to
        )
      ) /* bridge__record_valid_to */
    )
), cte__bridge_pit_hook AS (
  SELECT
    *,
    CONCAT_WS(
      '~',
      'peripheral|' || peripheral,
      'epoch__valid_from|' || bridge__record_valid_from::VARCHAR,
      FROM_UTF8(_pit_hook__activity__agreement_status_change_activity),
      FROM_UTF8(_pit_hook__agreement__insurance_agreement),
      FROM_UTF8(_pit_hook__person__employee),
      FROM_UTF8(_pit_hook__person__seller)
    ) AS _pit_hook__bridge
  FROM cte__pit_lookup
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__activity__agreement_status_change_activity::VARBINARY,
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _pit_hook__person__employee::VARBINARY,
  _pit_hook__person__seller::VARBINARY,
  _hook__activity__agreement_status_change_activity::VARBINARY,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_pit_hook
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
