MODEL (
  name agreement.ehs__tosca__deduped__policy,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key (_hook__policy),
    batch_size 30
  ),
  tags agreement_raw_ehs,
  start '2021-01-01',
  cron '@daily',
  partitioned_by DAY(meta_source_dts),
  description "see agreement.ehs__tosca__deduped__policy for more details",
);

WITH base AS (
  SELECT
    *,
    CONCAT_WS('~', 'tosca|', policedekningtype, policevariantident) AS _hook__policy
  FROM agreement.enr_tosca_policy_all
  WHERE
    1 = 1
    AND NOT policedekningtype IS NULL
    AND NOT ikraftdato IS NULL
    AND policebelobtype = 'PRMD'
    AND NOT policevariantident IS NULL
    AND policekategoritype = 'PRIV'
    AND insuranceagreement_typename IN ('POLICY', 'POLICY_H')
), dedup AS (
  SELECT
    *
  FROM base AS dedup_sub
  WHERE
    1 = 1
    AND dedup_sub.meta_source_dts BETWEEN @start_dt AND @end_dt
    AND kafka_offset = (
      SELECT
        MAX(kafka_offset)
      FROM agreement.enr_tosca_policy_all AS dedup_at
      WHERE
        1 = 1
        AND dedup_at.meta_source_dts BETWEEN @start_dt AND @end_dt
        AND NOT dedup_at.policedekningtype IS NULL
        AND NOT dedup_at.ikraftdato IS NULL
        AND dedup_at.policebelobtype = 'PRMD'
        AND NOT dedup_at.policevariantident IS NULL
        AND dedup_at.policekategoritype = 'PRIV'
        AND insuranceagreement_typename IN ('POLICY', 'POLICY_H')
        AND CONCAT_WS('~', 'tosca|', policedekningtype, policevariantident) = dedup_sub._hook__policy
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(ehs__tosca__dedup__policy) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
  WHERE
    1 = 1
)
SELECT
  *
FROM final
