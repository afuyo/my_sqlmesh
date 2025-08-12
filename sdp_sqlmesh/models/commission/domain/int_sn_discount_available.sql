MODEL (
  name commission.int_sn_discount_available,
  kind VIEW,
  cron '@daily'
);

@DEF(mapping_name, int_sn_discount_available);

@DEF(mapping_file, "sdp_sqlmesh/models/commission/sn_discount_available.yaml");

WITH base AS (
  SELECT
    A.POLICYNUMBERPMS,
    a.MODULENUMBER,
    P.AGENTNR1::INTEGER,
    LPAD(P.PRODUCTSEQUENCENO, 3, '0') AS PRODUCTSEQUENCENO,
    DTP.code AS product_code,
    a.UNIONCODE,
    a.STATUS, /* a.AGRCONCEPTDISCOUNTCODE, */
    A.AGREEMENTMASTERCOMPANYID,
    A.AGREEMENTCUSTOMERID,
    A.OFFERNO,
    P.VARIANTNAME,
    A.REGISTRATIONDATE,
    P.PRODUCTADJUSTMENTVALUE, /* P.CHANNELDISCOUNT, */
    P.PRODUCTADJUSTMENTCODE,
    P.DATA_OBJECT_ID,
    P.PRODUCTSTATE,
    DTP.category,
    DTP.DATA_TYPE_ID,
    ptrp.PROPERTY_TYPE_ID,
    ptrp.PROPERTY_TYPE_REF_ID,
    po1.LONG_VALUE AS product_discountavailable
  FROM sdp.agreement.ehs_sn_do_agreement_a_type1 AS a
  JOIN sdp.agreement.ehs_sn_data_object_link_type1 AS dlp
    ON a.DATA_OBJECT_ID = dlp.PARENT_DATA_OBJECT_ID
  JOIN sdp.agreement.ehs_sn_do_product_a_type1 AS p
    ON dlp.DATA_OBJECT_ID = p.DATA_OBJECT_ID
  JOIN sdp.agreement.ehs_sn_data_object_type1 AS dobp
    ON dobp.DATA_OBJECT_ID = p.DATA_OBJECT_ID
  JOIN sdp.agreement.ehs_sn_data_type_type1 AS dtp
    ON dtp.DATA_TYPE_ID = dobp.DATA_TYPE_ID
  JOIN sdp.agreement.ehs_sn_property_type_ref_type1 AS ptrp
    ON ptrp.PROPERTY_TYPE_ID = '7122' AND ptrp.DATA_TYPE_ID = dtp.DATA_TYPE_ID
  JOIN sdp.agreement.ehs_sn_property_object_1_type1 AS po1
    ON po1.PROPERTY_TYPE_REF_ID = ptrp.PROPERTY_TYPE_REF_ID
    AND po1.DATA_OBJECT_ID = P.DATA_OBJECT_ID
  WHERE
    NOT a.offerno IS NULL AND a.STATUS = 'produced' AND P.PRODUCTSTATE = 'produced'
)
SELECT
  @rename_ehs_to_acord(@mapping_name, @mapping_file)
FROM base
