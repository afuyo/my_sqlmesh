MODEL (
  name sales_dk.int__product_agreement,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__agreement__product_agreement
  ),
  description 'Business viewpoint of product_agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    product_agreement__afgangdato = 'Generated column for afgangdato',
    product_agreement__afgangselskabkode = 'Generated column for afgangselskabkode',
    product_agreement__afgangtype = 'Generated column for afgangtype',
    product_agreement__bruttodaekningialtbeloeb = 'Generated column for bruttodaekningialtbeloeb',
    product_agreement__forsident = 'Generated column for forsident',
    product_agreement__gruppenr = 'Generated column for gruppenr',
    product_agreement__helarligialtprm = 'Generated column for helarligialtprm',
    product_agreement__ikraftdato = 'Generated column for ikraftdato',
    product_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename',
    product_agreement__kafka_key = 'Generated column for kafka_key',
    product_agreement__kafka_offset = 'Generated column for kafka_offset',
    product_agreement__kafka_partition = 'Generated column for kafka_partition',
    product_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    product_agreement__kafka_topic = 'Generated column for kafka_topic',
    product_agreement__komplementerlobenr = 'Generated column for komplementerlobenr',
    product_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    product_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    product_agreement__minimumprm = 'Generated column for minimumprm',
    product_agreement__operation = 'Generated column for operation',
    product_agreement__policebelobtype = 'Generated column for policebelobtype',
    product_agreement__policebruttobelob = 'Generated column for policebruttobelob',
    product_agreement__policedekningtype = 'Generated column for policedekningtype',
    product_agreement__policekategoritype = 'Generated column for policekategoritype',
    product_agreement__policenettobelob = 'Generated column for policenettobelob',
    product_agreement__policevariantident = 'Generated column for policevariantident',
    product_agreement__produktbetegnelsetype = 'Generated column for produktbetegnelsetype',
    product_agreement__t1_1 = 'Generated column for t1_1',
    product_agreement__t2 = 'Generated column for t2',
    product_agreement__tilgangselskabkode = 'Generated column for tilgangselskabkode',
    product_agreement__tilgangtype = 'Generated column for tilgangtype',
    product_agreement__modified_date = 'Date when this record was last modified',
    product_agreement__record_loaded_at = 'Timestamp when this record was loaded into the system',
    product_agreement__record_updated_at = 'Timestamp when this record was last updated',
    product_agreement__record_version = 'Version number for this record',
    product_agreement__record_valid_from = 'Timestamp from which this record version is valid',
    product_agreement__record_valid_to = 'Timestamp until which this record version is valid',
    product_agreement__is_current_record = 'Flag indicating if this is the current valid version of the record'
  )
);

SELECT
  *
  EXCEPT (_hook__agreement__product_agreement, _hook__agreement__insurance_agreement)
FROM agreement.bag__tosca__product_agreement
