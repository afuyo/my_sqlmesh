MODEL (
  name sales_dk.bridge__bag__tosca__insurance_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags bridge,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__agreement__insurance_agreement
  ),
  description 'Bridge viewpoint of insurance_agreement agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    _pit_hook__agreement__insurance_agreement = 'Point-in-time hook for insurance_agreement agreement',
    _hook__agreement__insurance_agreement = 'Primary hook to insurance_agreement agreement',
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
    'bag__tosca__insurance_agreement' AS peripheral,
    _pit_hook__agreement__insurance_agreement,
    _hook__agreement__insurance_agreement,
    insurance_agreement__record_loaded_at AS bridge__record_loaded_at,
    insurance_agreement__record_updated_at AS bridge__record_updated_at,
    insurance_agreement__record_valid_from AS bridge__record_valid_from,
    insurance_agreement__record_valid_to AS bridge__record_valid_to,
    insurance_agreement__is_current_record AS bridge__is_current_record
  FROM agreement.bag__tosca__insurance_agreement
), cte__bridge_pit_hook AS (
  SELECT
    *,
    CONCAT_WS(
      '~',
      'peripheral|' || peripheral,
      'epoch__valid_from|' || bridge__record_valid_from::VARCHAR,
      FROM_UTF8(_pit_hook__agreement__insurance_agreement)
    ) AS _pit_hook__bridge
  FROM cte__bridge
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _hook__agreement__insurance_agreement::VARBINARY,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_pit_hook
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
