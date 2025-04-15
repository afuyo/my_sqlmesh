MODEL (
  name sales_dk.bridge__bag__sf__employee,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags bridge,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__person__employee
  ),
  description 'Bridge viewpoint of person hook data: Generated table for agreement.enr_sf_empjob_usernav',
  column_descriptions (
    _pit_hook__person__employee = 'Point-in-time hook for person hook',
    _hook__person__employee = 'Primary hook to person hook',
    _pit_hook__person__seller = 'Point-in-time hook for seller person',
    _hook__person__seller = 'Primary hook to seller person',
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
    'bag__sf__employee' AS peripheral,
    _pit_hook__person__employee,
    _hook__person__employee,
    _pit_hook__person__seller,
    _hook__person__seller,
    employee__record_loaded_at AS bridge__record_loaded_at,
    employee__record_updated_at AS bridge__record_updated_at,
    employee__record_valid_from AS bridge__record_valid_from,
    employee__record_valid_to AS bridge__record_valid_to,
    employee__is_current_record AS bridge__is_current_record
  FROM agreement.bag__sf__employee
), cte__bridge_pit_hook AS (
  SELECT
    *,
    CONCAT_WS(
      '~',
      'peripheral|' || peripheral,
      'epoch__valid_from|' || bridge__record_valid_from::VARCHAR,
      FROM_UTF8(_pit_hook__person__employee)
    ) AS _pit_hook__bridge
  FROM cte__bridge
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__person__employee::VARBINARY,
  _hook__person__employee::VARBINARY,
  _pit_hook__person__seller::VARBINARY,
  _hook__person__seller::VARBINARY,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP(6),
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_pit_hook
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
