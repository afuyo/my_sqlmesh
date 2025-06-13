MODEL (
  name party.bag__tosca__agreement_holder,
  kind INCREMENTAL_BY_UNIQUE_KEY (
    unique_key _pit_hook__person__agreement_holder
  ),
  tags hook,
  grain (_pit_hook__person__agreement_holder, _hook__person__agreement_holder),
  description 'Hook viewpoint of bag__tosca__agreement_holder data: Generated table for agreement.rhs_tnku021',
  references (
    _hook__agreement__insurance_agreement
  ),
  column_descriptions (
    agreement_holder__ff_nr = 'Generated column for ff_nr',
    agreement_holder__produkt_noegleart = 'Generated column for produkt_noegleart',
    agreement_holder__produkt_nr = 'Generated column for produkt_nr',
    agreement_holder__produkt_rolle_nr = 'Generated column for produkt_rolle_nr',
    agreement_holder__produkt_rolle_lbnr = 'Generated column for produkt_rolle_lbnr',
    agreement_holder__sikkerhed_gruppe1 = 'Generated column for sikkerhed_gruppe1',
    agreement_holder__sikkerhed_gruppe2 = 'Generated column for sikkerhed_gruppe2',
    agreement_holder__sikkerhed_gruppe3 = 'Generated column for sikkerhed_gruppe3',
    agreement_holder__supl_betal_type = 'Generated column for supl_betal_type',
    agreement_holder__ret_sbh = 'Generated column for ret_sbh',
    agreement_holder__ret_timestamp = 'Generated column for ret_timestamp',
    agreement_holder__opret_sbh = 'Generated column for opret_sbh',
    agreement_holder__opret_timestamp = 'Generated column for opret_timestamp',
    agreement_holder__opret_program = 'Generated column for opret_program',
    agreement_holder__opret_program_bib = 'Generated column for opret_program_bib',
    agreement_holder__supl_betal_nr = 'Generated column for supl_betal_nr',
    agreement_holder__operation = 'Generated column for operation',
    agreement_holder__changesequence = 'Generated column for changesequence',
    agreement_holder__timestamp = 'Generated column for timestamp',
    agreement_holder__streamposition = 'Generated column for streamposition',
    agreement_holder__transactionid = 'Generated column for transactionid',
    agreement_holder__changemask = 'Generated column for changemask',
    agreement_holder__columnmask = 'Generated column for columnmask',
    agreement_holder__externalschemaid = 'Generated column for externalschemaid',
    agreement_holder__transactioneventcounter = 'Generated column for transactioneventcounter',
    agreement_holder__transactionlastevent = 'Generated column for transactionlastevent',
    agreement_holder__kafka_key = 'Generated column for kafka_key',
    agreement_holder__kafka_offset = 'Generated column for kafka_offset',
    agreement_holder__kafka_partition = 'Generated column for kafka_partition',
    agreement_holder__kafka_timestamp = 'Generated column for kafka_timestamp',
    agreement_holder__kafka_topic = 'Generated column for kafka_topic',
    agreement_holder__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    agreement_holder__record_loaded_at = 'Timestamp when this record was loaded into the system',
    agreement_holder__record_updated_at = 'Timestamp when this record was last updated',
    agreement_holder__record_version = 'Version number for this record',
    agreement_holder__record_valid_from = 'Timestamp from which this record version is valid',
    agreement_holder__record_valid_to = 'Timestamp until which this record version is valid',
    agreement_holder__is_current_record = 'Flag indicating if this is the current valid version of the record',
    _hook__person__agreement_holder = 'Reference hook to agreement_holder person',
    _hook__agreement__insurance_agreement = 'Reference hook to insurance_agreement agreement',
    _pit_hook__person__agreement_holder = 'Point-in-time hook that combines the primary hook with a validity timestamp'
  )
);

WITH staging AS (
  SELECT
    ff_nr AS agreement_holder__ff_nr,
    produkt_noegleart AS agreement_holder__produkt_noegleart,
    produkt_nr AS agreement_holder__produkt_nr,
    REVERSE(produkt_nr) AS agreement_holder__policevariantident,
    produkt_rolle_nr AS agreement_holder__produkt_rolle_nr,
    CASE
      WHEN produkt_rolle_nr = '32'
      THEN 'PREP'
      WHEN produkt_rolle_nr = '01'
      THEN 'POLI'
      ELSE 'Unknown'
    END AS agreement_holder__insurance_agreement_kind,
    produkt_rolle_lbnr AS agreement_holder__produkt_rolle_lbnr,
    sikkerhed_gruppe1 AS agreement_holder__sikkerhed_gruppe1,
    sikkerhed_gruppe2 AS agreement_holder__sikkerhed_gruppe2,
    sikkerhed_gruppe3 AS agreement_holder__sikkerhed_gruppe3,
    supl_betal_type AS agreement_holder__supl_betal_type,
    ret_sbh AS agreement_holder__ret_sbh,
    ret_timestamp AS agreement_holder__ret_timestamp,
    opret_sbh AS agreement_holder__opret_sbh,
    opret_timestamp AS agreement_holder__opret_timestamp,
    opret_program AS agreement_holder__opret_program,
    opret_program_bib AS agreement_holder__opret_program_bib,
    supl_betal_nr AS agreement_holder__supl_betal_nr,
    operation AS agreement_holder__operation,
    changesequence AS agreement_holder__changesequence,
    timestamp AS agreement_holder__timestamp,
    streamposition AS agreement_holder__streamposition,
    transactionid AS agreement_holder__transactionid,
    changemask AS agreement_holder__changemask,
    columnmask AS agreement_holder__columnmask,
    externalschemaid AS agreement_holder__externalschemaid,
    transactioneventcounter AS agreement_holder__transactioneventcounter,
    transactionlastevent AS agreement_holder__transactionlastevent,
    kafka_key AS agreement_holder__kafka_key,
    kafka_offset AS agreement_holder__kafka_offset,
    kafka_partition AS agreement_holder__kafka_partition,
    kafka_timestamp AS agreement_holder__kafka_timestamp,
    kafka_topic AS agreement_holder__kafka_topic,
    meta_kafka_dts AS agreement_holder__meta_kafka_dts,
    ret_timestamp::TIMESTAMP AS agreement_holder__modified_date,
    ROW_NUMBER() OVER (PARTITION BY agreement_holder__ff_nr ORDER BY ret_timestamp::TIMESTAMP) AS agreement_holder__record_version,
    ret_timestamp::TIMESTAMP(6) AS agreement_holder__record_loaded_at
  FROM party.ehs__fks__deduped__tnku021
), validity1 AS (
  SELECT
    *,
    CASE
      WHEN agreement_holder__record_version = 1
      THEN '1970-01-01 00:00:00'::TIMESTAMP
      ELSE agreement_holder__record_loaded_at
    END AS agreement_holder__record_valid_from,
    COALESCE(
      LEAD(agreement_holder__record_loaded_at) OVER (PARTITION BY agreement_holder__ff_nr ORDER BY agreement_holder__record_loaded_at),
      '9999-12-31 23:59:59'::TIMESTAMP
    ) AS agreement_holder__record_valid_to
  FROM staging
), validity2 AS (
  SELECT
    *,
    agreement_holder__record_valid_to = '9999-12-31 23:59:59'::TIMESTAMP AS agreement_holder__is_current_record,
    CASE
      WHEN agreement_holder__is_current_record
      THEN agreement_holder__record_loaded_at
      ELSE agreement_holder__record_valid_to
    END AS agreement_holder__record_updated_at
  FROM validity1
), hooks AS (
  SELECT
    CONCAT_WS(
      '~',
      'person__agreement_holder__tosca|',
      agreement_holder__ff_nr,
      agreement_holder__produkt_rolle_nr
    ) AS _hook__person__agreement_holder,
    CONCAT_WS(
      '~',
      'agreement__insurance_agreement__tosca|',
      agreement_holder__policevariantident,
      agreement_holder__insurance_agreement_kind
    ) AS _hook__agreement__insurance_agreement,
    CONCAT_WS(
      '~',
      _hook__person__agreement_holder,
      'epoch__valid_from|' || agreement_holder__record_valid_from::VARCHAR
    ) AS _pit_hook__person__agreement_holder,
    *
  FROM validity2
)
SELECT
  _pit_hook__person__agreement_holder::VARBINARY,
  _hook__person__agreement_holder::VARBINARY,
  _hook__agreement__insurance_agreement::VARBINARY,
  agreement_holder__ff_nr::VARCHAR,
  agreement_holder__produkt_noegleart::VARCHAR,
  agreement_holder__produkt_nr::VARCHAR,
  agreement_holder__policevariantident::VARCHAR,
  agreement_holder__produkt_rolle_nr::VARCHAR,
  agreement_holder__produkt_rolle_lbnr::VARCHAR,
  agreement_holder__sikkerhed_gruppe1::VARCHAR,
  agreement_holder__sikkerhed_gruppe2::VARCHAR,
  agreement_holder__sikkerhed_gruppe3::VARCHAR,
  agreement_holder__supl_betal_type::VARCHAR,
  agreement_holder__ret_sbh::VARCHAR,
  agreement_holder__ret_timestamp::VARCHAR,
  agreement_holder__opret_sbh::VARCHAR,
  agreement_holder__opret_timestamp::VARCHAR,
  agreement_holder__opret_program::VARCHAR,
  agreement_holder__opret_program_bib::VARCHAR,
  agreement_holder__supl_betal_nr::VARCHAR,
  agreement_holder__operation::VARCHAR,
  agreement_holder__changesequence::VARCHAR,
  agreement_holder__timestamp::VARCHAR,
  agreement_holder__streamposition::VARCHAR,
  agreement_holder__transactionid::VARCHAR,
  agreement_holder__changemask::VARCHAR,
  agreement_holder__columnmask::VARCHAR,
  agreement_holder__externalschemaid::VARCHAR,
  agreement_holder__transactioneventcounter::BIGINT,
  agreement_holder__transactionlastevent::VARCHAR,
  agreement_holder__kafka_key::VARCHAR,
  agreement_holder__kafka_offset::BIGINT,
  agreement_holder__kafka_partition::VARCHAR,
  agreement_holder__kafka_timestamp::BIGINT,
  agreement_holder__kafka_topic::VARCHAR,
  agreement_holder__meta_kafka_dts::VARCHAR,
  agreement_holder__modified_date::TIMESTAMP(6),
  agreement_holder__record_loaded_at::TIMESTAMP,
  agreement_holder__record_updated_at::TIMESTAMP(6),
  agreement_holder__record_version::VARCHAR,
  agreement_holder__record_valid_from::TIMESTAMP,
  agreement_holder__record_valid_to::TIMESTAMP,
  agreement_holder__is_current_record::BOOLEAN,
  @generate_invocation_id(party.bag__tosca__agreement_holder) AS invocation_id,
  @generate_invocation_ts()::TIMESTAMP(6) AS invocation_ts
FROM hooks
WHERE
  1 = 1 AND agreement_holder__record_updated_at BETWEEN @start_dt AND @end_dt
