MODEL (
  name sales_dk.int__agreement_status_change_activity,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__activity__agreement_status_change_activity
  ),
  description 'Business viewpoint of agreement_status_change_activity data: Generated table for agreement.ehs_tosca_sagstyrakt1',
  column_descriptions (
    agreement_status_change_activity__aktivitetbeskrivelse = 'Generated column for aktivitetbeskrivelse',
    agreement_status_change_activity__aktivitetdato = 'Generated column for aktivitetdato',
    agreement_status_change_activity__aktivitetnr = 'Generated column for aktivitetnr',
    agreement_status_change_activity__aktivitettype = 'Generated column for aktivitettype',
    agreement_status_change_activity__edi = 'Generated column for edi',
    agreement_status_change_activity__ffnr = 'Generated column for ffnr',
    agreement_status_change_activity__fors = 'Generated column for fors',
    agreement_status_change_activity__kafka_key = 'Generated column for kafka_key',
    agreement_status_change_activity__kafka_offset = 'Generated column for kafka_offset',
    agreement_status_change_activity__kafka_partition = 'Generated column for kafka_partition',
    agreement_status_change_activity__kafka_timestamp = 'Generated column for kafka_timestamp',
    agreement_status_change_activity__kafka_topic = 'Generated column for kafka_topic',
    agreement_status_change_activity__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    agreement_status_change_activity__mfen = 'Generated column for mfen',
    agreement_status_change_activity__operation = 'Generated column for operation',
    agreement_status_change_activity__opretdato = 'Generated column for opretdato',
    agreement_status_change_activity__opretid = 'Generated column for opretid',
    agreement_status_change_activity__oprettid = 'Generated column for oprettid',
    agreement_status_change_activity__t1_1 = 'Generated column for t1_1',
    agreement_status_change_activity__t2 = 'Generated column for t2',
    agreement_status_change_activity__uska = 'Generated column for uska',
    agreement_status_change_activity__vaid = 'Generated column for vaid',
    agreement_status_change_activity__meta_source_dts = 'Generated column for meta_source_dts',
    agreement_status_change_activity__id = 'Generated column for id',
    agreement_status_change_activity__modified_date = 'Date when this record was last modified',
    agreement_status_change_activity__record_loaded_at = 'Timestamp when this record was loaded into the system',
    agreement_status_change_activity__record_updated_at = 'Timestamp when this record was last updated',
    agreement_status_change_activity__record_version = 'Version number for this record',
    agreement_status_change_activity__record_valid_from = 'Timestamp from which this record version is valid',
    agreement_status_change_activity__record_valid_to = 'Timestamp until which this record version is valid',
    agreement_status_change_activity__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

SELECT
  *
  EXCEPT (_hook__activity__agreement_status_change_activity, _hook__person__seller, _hook__agreement__insurance_agreement)
FROM agreement.bag__tosca__agreement_status_change_activity
