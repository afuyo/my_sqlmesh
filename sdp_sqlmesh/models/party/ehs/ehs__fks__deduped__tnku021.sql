MODEL (
  name party.ehs__fks__deduped__tnku021,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _id
  ),
  tags party_raw_ehs,
  start '2021-01-01',
  cron '@daily',
  description 'This dataset  containt exact dupplicates. We use analytical functions to deduplicate the data.
  The reason for this is that correlated subquery(max/group by) did not offer any performance benefits over rown_number() in this case.
  The logice is to deduplicate the data and keep only the latest record for each unique key combination i.e. ff_nr,produkt_noegleart,produkt_nr,produkt_rolle_nr
  So for example for this set of duplicated records:
  "ff_nr","produkt_noegleart","produkt_nr","produkt_rolle_nr","produkt_rolle_lbnr","operation","kafka_offset"
  "63543103217162207002","01","6480000066841","5","1",INSERT,133181224
  "63543103217162207002","01","6480000066841","5","1",INSERT,133181224
  "63543103217162207002","16","6480000066841","5","1",DELETE,133181226
  "63543103217162207002","16","6480000066841","5","1",DELETE,133181226
  "63543103217162207002","16","6480000066841","5","1",INSERT,133221152
  "63543103217162207002","16","6480000066841","5","1",INSERT,133221152
  "63543103217162207002","16","6480000066841","5","1",INSERT,147759969

  We will keep only :
  "63543103217162207002","01","6480000066841","5","1",INSERT,133181224
  "63543103217162207002","16","6480000066841","5","1",INSERT,147759969  '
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
), hooks AS (
  SELECT
    *,
    CONCAT_WS('~', 'party.rhs_tnku021|', ff_nr, produkt_noegleart, produkt_nr, produkt_rolle_nr) AS _id
  FROM base
  WHERE
    1 = 1
), dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY FROM_BIG_ENDIAN_64(XXHASH64(_id::VARBINARY)) ORDER BY kafka_offset DESC) AS row_num
  FROM hooks
), final AS (
  SELECT
    *,
    @generate_invocation_id(ehs__fks__deduped__tnku021) AS invocation_id,
    @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
  FROM dedup
  WHERE
    row_num = 1
)
SELECT
  *
FROM final
WHERE
  1 = 1 AND meta_kafka_dts BETWEEN @start_dt AND @end_dt
