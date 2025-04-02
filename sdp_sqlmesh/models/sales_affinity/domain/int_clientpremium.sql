/* This file is manually added by Pernilla Irevång april-25 */
MODEL (
  name sales_affinity.int_clientpremium,
  kind VIEW
);

SELECT
  financialprovision_id,
  financialprovision_amount,
  financialprovision_amountcurrency,
  financialprovision_description,
  financialprovision_txidentifier,
  financialprovision_txmetachange,
  financialprovision_txmetaloadtime,
  financialprovision_txmetasource,
  financialprovision_txmetasourceeventtime,
  financialprovision_txmetasourceeventtimelocal,
  financialprovision_txmetasourcekey,
  financialprovision_financialprovisionspecification_isbasedonspecificationid,
  financialprovision_insuranceagreement_providingagreementbaseid,
  financialprovisionspecification_id,
  financialprovisionspecification_description,
  financialprovisionspecification_internalname,
  financialprovisionspecification_name,
  financialprovisionspecification_txmetachange,
  financialprovisionspecification_txmetasourcekey
FROM finance.enr_financialprovision AS fp
INNER JOIN finance.enr_financialprovisionspecification AS fps
  ON fp.financialprovision_financialprovisionspecification_isbasedonspecificationid = fps.financialprovisionspecification_id
WHERE
  financialprovisionspecification_internalname = 'RiskPremium_Ext'
  AND financialprovisionspecification_txmetachange = 'UpsertReplace'
  AND financialprovision_txmetachange = 'UpsertReplace'
  AND financialprovision_txmetasource = 'GWAFF'
