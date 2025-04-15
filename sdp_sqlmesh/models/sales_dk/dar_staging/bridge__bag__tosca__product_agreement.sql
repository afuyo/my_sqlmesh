MODEL (
  name sales_dk.bridge__bag__tosca__product_agreement,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__bridge
  ),
  tags bridge,
  grain (
    _pit_hook__bridge
  ),
  references (
    _pit_hook__agreement__insurance_agreement,
    _pit_hook__agreement__product_agreement
  ),
  description 'Bridge viewpoint of product_agreement agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    _pit_hook__agreement__insurance_agreement = 'Point-in-time hook for insurance_agreement agreement',
    _pit_hook__agreement__product_agreement = 'Point-in-time hook for product_agreement agreement',
    _hook__agreement__product_agreement = 'Primary hook to product_agreement agreement',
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
    'bag__tosca__product_agreement' AS peripheral,
    _pit_hook__agreement__product_agreement,
    _hook__agreement__product_agreement,
    _hook__agreement__insurance_agreement,
    product_agreement__record_loaded_at AS bridge__record_loaded_at,
    product_agreement__record_updated_at AS bridge__record_updated_at,
    product_agreement__record_valid_from AS bridge__record_valid_from,
    product_agreement__record_valid_to AS bridge__record_valid_to,
    product_agreement__is_current_record AS bridge__is_current_record
  FROM agreement.bag__tosca__product_agreement
), cte__pit_lookup AS (
  SELECT
    cte__bridge.peripheral,
    cte__bridge._pit_hook__agreement__product_agreement,
    bridge__bag__tosca__insurance_agreement._pit_hook__agreement__insurance_agreement,
    cte__bridge._hook__agreement__product_agreement,
    GREATEST(
      cte__bridge.bridge__record_loaded_at,
      bridge__bag__tosca__insurance_agreement.bridge__record_loaded_at
    ) AS bridge__record_loaded_at,
    GREATEST(
      cte__bridge.bridge__record_updated_at,
      bridge__bag__tosca__insurance_agreement.bridge__record_updated_at
    ) AS bridge__record_updated_at,
    GREATEST(
      cte__bridge.bridge__record_valid_from,
      bridge__bag__tosca__insurance_agreement.bridge__record_valid_from
    ) AS bridge__record_valid_from,
    LEAST(
      cte__bridge.bridge__record_valid_to,
      bridge__bag__tosca__insurance_agreement.bridge__record_valid_to
    ) AS bridge__record_valid_to,
    ALL_MATCH(
      ARRAY[cte__bridge.bridge__is_current_record, bridge__bag__tosca__insurance_agreement.bridge__is_current_record],
      x -> CONTAINS(ARRAY[TRUE], x)
    ) AS bridge__is_current_record
  FROM cte__bridge
  LEFT JOIN sales_dk.bridge__bag__tosca__insurance_agreement
    ON cte__bridge._hook__agreement__insurance_agreement = bridge__bag__tosca__insurance_agreement._hook__agreement__insurance_agreement
    AND /* AND cte__bridge.bridge__record_valid_from >= bridge__bag__tosca__insurance_agreement.bridge__record_valid_from */ /* AND cte__bridge.bridge__record_valid_to <= bridge__bag__tosca__insurance_agreement.bridge__record_valid_to */ DATE_TRUNC('SECOND', cte__bridge.bridge__record_valid_from) >= DATE_TRUNC(
      'SECOND',
      GREATEST(
        cte__bridge.bridge__record_valid_from,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_from
      )
    )
    AND DATE_TRUNC('SECOND', cte__bridge.bridge__record_valid_to) <= DATE_TRUNC(
      'SECOND',
      LEAST(
        cte__bridge.bridge__record_valid_to,
        bridge__bag__tosca__insurance_agreement.bridge__record_valid_to
      )
    )
), cte__bridge_pit_hook AS (
  SELECT
    *,
    CONCAT_WS(
      '~',
      'peripheral|' || peripheral,
      'epoch__valid_from|' || bridge__record_valid_from::VARCHAR,
      FROM_UTF8(_pit_hook__agreement__insurance_agreement),
      FROM_UTF8(_pit_hook__agreement__product_agreement)
    ) AS _pit_hook__bridge
  FROM cte__pit_lookup
)
SELECT
  peripheral::VARCHAR,
  _pit_hook__bridge::VARBINARY,
  _pit_hook__agreement__insurance_agreement::VARBINARY,
  _pit_hook__agreement__product_agreement::VARBINARY,
  _hook__agreement__product_agreement::VARBINARY,
  bridge__record_loaded_at::TIMESTAMP,
  bridge__record_updated_at::TIMESTAMP,
  bridge__record_valid_from::TIMESTAMP,
  bridge__record_valid_to::TIMESTAMP,
  bridge__is_current_record::BOOLEAN
FROM cte__bridge_pit_hook
WHERE
  1 = 1 AND bridge__record_updated_at BETWEEN @start_dt AND @end_dt
