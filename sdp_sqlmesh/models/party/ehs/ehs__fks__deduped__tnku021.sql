MODEL (
  name party.ehs__fks__deduped__tnku021,
  kind FULL,
  tags party_raw_ehs,
  start '2021-01-01',
  cron '@daily'
);

WITH base AS (
  SELECT
    ff_nr,
    produkt_noegleart,
    produkt_nr,
    produkt_rolle_nr,
    produkt_rolle_lbnr,
    sikkerhed_gruppe1,
    sikkerhed_gruppe2,
    sikkerhed_gruppe3,
    supl_betal_type,
    ret_sbh,
    ret_timestamp,
    opret_sbh,
    opret_timestamp,
    opret_program,
    opret_program_bib,
    supl_betal_nr,
    operation,
    changesequence,
    timestamp,
    streamposition,
    transactionid,
    changemask,
    columnmask,
    externalschemaid,
    transactioneventcounter,
    transactionlastevent,
    kafka_key,
    kafka_offset,
    kafka_partition,
    kafka_timestamp,
    kafka_topic,
    meta_kafka_dts
  FROM party.rhs_tnku021
  WHERE
    1 = 1
), dedup AS (
  SELECT
    *
  FROM base AS dedup_sub
  WHERE
    1 = 1
    AND /* AND dedup_sub.meta_source_dts BETWEEN @start_dt AND @end_dt */ kafka_offset = (
      SELECT
        MAX(kafka_offset)
      FROM party.rhs_tnku021 AS dedup_at
      WHERE
        1 = 1
        AND /* AND dedup_at.meta_source_dts BETWEEN @start_dt AND @end_dt */ dedup_sub.ff_nr = dedup_at.ff_nr
        AND /*  AND dedup_sub.produkt_noegleart= dedup_at.produkt_noegleart */ dedup_sub.produkt_rolle_nr = dedup_at.produkt_rolle_nr
    )
), final AS (
  SELECT
    *,
    @generate_invocation_id(ehs__fks__deduped__tnku021) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
  WHERE
    1 = 1
)
SELECT
  *
FROM final
