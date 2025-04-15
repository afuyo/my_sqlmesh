MODEL (
  name sales_dk.insurance_agreement,
  kind VIEW,
  tags unified_star_schema,
  grain (
    _pit_hook__agreement__insurance_agreement
  ),
  description 'Business viewpoint of insurance_agreement data: Generated table for agreement.enr_tosca_policy_all',
  column_descriptions (
    insurance_agreement__Identifier = 'Generated column for forsident',
    insurance_agreement__IssueDateTime /* insurance_agreement__forsident = 'Generated column for forsident', */ = 'Generated column for ikraftdato',
    insurance_agreement__InsuranceAgreementKind /* insurance_agreement__insuranceagreement_typename = 'Generated column for insuranceagreement_typename', */ = 'Generated column for insuranceagreement_typename',
    insurance_agreement__kafka_key = 'Generated column for kafka_key',
    insurance_agreement__kafka_offset = 'Generated column for kafka_offset',
    insurance_agreement__kafka_partition = 'Generated column for kafka_partition',
    insurance_agreement__kafka_timestamp = 'Generated column for kafka_timestamp',
    insurance_agreement__kafka_topic = 'Generated column for kafka_topic',
    insurance_agreement__Version /* insurance_agreement__komplementerlobenr = 'Generated column for komplementerlobenr', */ = 'Generated column for komplementerlobenr',
    insurance_agreement__meta_kafka_dts = 'Generated column for meta_kafka_dts',
    insurance_agreement__meta_source_dts = 'Generated column for meta_source_dts',
    insurance_agreement__policevariantident = 'Generated column for policevariantident',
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

@DEF(mapping_name, bag__tosca__insurance_agreement_to_insurance_agreement);

@DEF(mapping_file, "sdp_sqlmesh/models/sales_dk/dataobjectmappings.yaml");

WITH mapping AS (
  SELECT
    _pit_hook__agreement__insurance_agreement,
    @rename_ehs_to_acord(@mapping_name, @mapping_file)
  FROM agreement.bag__tosca__insurance_agreement
  WHERE
    1 = 1
), final AS (
  SELECT
    *
  FROM mapping
)
SELECT
  *
FROM final
