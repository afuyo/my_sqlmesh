MODEL (
  name sales_dk.int_agreementstatuschangeactivity_dk,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

@DEF(mapping_name, ehs_tosca_sagstyrakt1_to_int_agreementstatuschangingactivity);

WITH vaid /* regexp_like(edi, '^[0-9A-Fa-f]+$') */ AS (
  SELECT
    @rename_ehs_to_acord(@mapping_name),
    @hex_to_decimal(vaid, polvarident)
  FROM agreement.ehs_tosca_sagstyrakt1
  WHERE
    REGEXP_LIKE(vaid, '^[0-9A-Fa-f]+$')
), edi AS (
  SELECT
    @rename_ehs_to_acord(@mapping_name),
    @hex_to_decimal(edi, polvarident)
  FROM agreement.ehs_tosca_sagstyrakt1
  WHERE
    REGEXP_LIKE(edi, '^[0-9A-Fa-f]+$')
), final AS (
  SELECT
    *
  FROM vaid
  UNION ALL
  SELECT
    *
  FROM edi
)
SELECT
  *
FROM final
