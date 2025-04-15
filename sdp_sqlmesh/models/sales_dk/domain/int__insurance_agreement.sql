MODEL (
  name sales_dk.int__insurance_agreement,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__agreement__insurance_agreement
  ),
  description 'Business viewpoint of insurance_agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    insurance_agreement__afgangdato = 'Generated column for afgangdato',
    insurance_agreement__afgangselskabkode = 'Generated column for afgangselskabkode',
    insurance_agreement__afgangtype = 'Generated column for afgangtype',
    insurance_agreement__bruttodaekningialtbeloeb = 'Generated column for bruttodaekningialtbeloeb',
    insurance_agreement__forsident = 'Generated column for forsident',
    insurance_agreement__gruppenr = 'Generated column for gruppenr',
    insurance_agreement__helarligialtprm = 'Generated column for helarligialtprm',
    insurance_agreement__ikraftdato = 'Generated column for ikraftdato',
    insurance_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    insurance_agreement__kafka_key = 'Generated column for kafka_key',
    insurance_agreement__kafka_offset = 'Generated column for kafka_offset',
    insurance_agreement__kafka_partition = 'Generated column for kafka_partition',
    insurance_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    insurance_agreement__kafka_topic = 'Generated column for kafka_topic',
    insurance_agreement__komplementerlobenr = 'Generated column for komplementerlobenr',
    insurance_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    insurance_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    insurance_agreement__minimumprm = 'Generated column for minimumprm',
    insurance_agreement__operation = 'Generated column for operation',
    insurance_agreement__policebelobtype = 'Generated column for policebelobtype',
    insurance_agreement__policebruttobelob = 'Generated column for policebruttobelob',
    insurance_agreement__policedekningtype = 'Generated column for policedekningtype',
    insurance_agreement__policekategoritype = 'Generated column for policekategoritype',
    insurance_agreement__policenettobelob = 'Generated column for policenettobelob',
    insurance_agreement__policevariantident = 'Generated column for policevariantident',
    insurance_agreement__produktbetegnelsetype = 'Generated column for produktbetegnelsetype',
    insurance_agreement__t1_1 = 'Generated column for t1_1',
    insurance_agreement__t2 = 'Generated column for t2',
    insurance_agreement__tilgangselskabkode = 'Generated column for tilgangselskabkode',
    insurance_agreement__tilgangtype = 'Generated column for tilgangtype',
    insurance_agreement__modified_date = 'Date when this record was last modified',
    insurance_agreement__record_loaded_at = 'Timestamp when this record was loaded into the system',
    insurance_agreement__record_updated_at = 'Timestamp when this record was last updated',
    insurance_agreement__record_version = 'Version number for this record',
    insurance_agreement__record_valid_from = 'Timestamp from which this record version is valid',
    insurance_agreement__record_valid_to = 'Timestamp until which this record version is valid',
    insurance_agreement__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

SELECT
  *
  EXCEPT (_hook__agreement__insurance_agreement)
FROM agreement.bag__tosca__insurance_agreement
