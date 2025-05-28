MODEL (
  enabled TRUE,
  name sales_dk.int__agreement_holder,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__person__agreement_holder
  ),
  description 'Business viewpoint of agreement_holder data: Generated table for agreement.rhs_tnku021',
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
    agreement_holder__modified_date = 'Date when this record was last modified',
    agreement_holder__record_loaded_at = 'Timestamp when this record was loaded into the system',
    agreement_holder__record_updated_at = 'Timestamp when this record was last updated',
    agreement_holder__record_version = 'Version number for this record',
    agreement_holder__record_valid_from = 'Timestamp from which this record version is valid',
    agreement_holder__record_valid_to = 'Timestamp until which this record version is valid',
    agreement_holder__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

SELECT
  *
  EXCEPT (_hook__person__agreement_holder, _hook__agreement__insurance_agreement)
FROM party.bag__tosca__agreement_holder
