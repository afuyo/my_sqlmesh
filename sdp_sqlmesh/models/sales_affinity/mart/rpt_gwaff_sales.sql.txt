MODEL (
  name sales_affinity.rpt_gwaff_sales,
  kind VIEW
);

WITH base /* where product in ('W100000005423', 'W100000106628') */ AS (
  SELECT
    activity_id,
    FROM_ISO8601_TIMESTAMP(ts)::TIMESTAMP(6) AS ts,
    product AS Product,
    activity AS Activity,
    anonymous_product_id AS Anonymous_Product_Id,
    FORMAT('%.2f', COALESCE(revenue_impact::DOUBLE, 0.0)) AS Revenue_Impact,
    activity_occurrence AS Activity_Occurrence,
    activity_repeated_at,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreement_identifier') AS Policy_Number,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_salesdate') AS Sales_Date,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreement_typename') AS Policy_Type,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyterm_insuranceagreement_typename') AS Term_Type,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyterm_insuranceagreement_version') AS Term_Version,
    JSON_EXTRACT_SCALAR(
      feature_json,
      '$.policyterm_insuranceagreement_txagreementidentifier_referencedassignedidentifierid'
    ) AS Winsure_Policy_Key,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyterm_insuranceagreement_identifier') AS Winsure_Contract_Number,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyterm_insuranceagreement_effectiveperiodstart') AS Term_Effective_Start_Date,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyterm_insuranceagreement_effectiveperiodend') AS Term_Effective_End_Date,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_effectiveperiodstart') AS Period_Effective_Start_Date,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_effectiveperiodend') AS Period_Effective_End_Date,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_identifier') AS Period_Number,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_renewalindicator') AS Renewal_Indicator,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_typename') AS Period_Type,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_version') AS Period_Version,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreementstatus_code') AS Policy_Status_Code,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreementstatus_name') AS Policy_Status_Name,
    JSON_EXTRACT_SCALAR(feature_json, '$.insuranceagreementstatus_reason') AS Policy_Status_Reason,
    JSON_EXTRACT_SCALAR(feature_json, '$.structuralcomponent_identifier') AS Reference_Number,
    JSON_EXTRACT_SCALAR(feature_json, '$.structuralcomponent_name') AS Item_Description,
    JSON_EXTRACT_SCALAR(feature_json, '$.structuralcomponent_txtypecode') AS Item_Code,
    JSON_EXTRACT_SCALAR(feature_json, '$.coverage_txmetasourceeventtime') AS coverage_txmetasourceeventtime,
    JSON_EXTRACT_SCALAR(feature_json, '$.coverage_txtypecode') AS Item_Coverage,
    JSON_EXTRACT_SCALAR(feature_json, '$.covprem_premiumprovisionspecification_name') AS premiumprovspec_name,
    JSON_EXTRACT_SCALAR(feature_json, '$.product_productspecification_name') AS Product_Name,
    JSON_EXTRACT_SCALAR(feature_json, '$.product_productspecification_version') AS Product_Version,
    JSON_EXTRACT_SCALAR(feature_json, '$.productgroup_productspecification_name') AS Line_Of_Business,
    JSON_EXTRACT_SCALAR(feature_json, '$.category_name') AS Product_Category,
    JSON_EXTRACT_SCALAR(feature_json, '$.manufactureditem_brandname') AS Brand_Name,
    JSON_EXTRACT_SCALAR(feature_json, '$.seller_partyname_fullname') AS Store,
    JSON_EXTRACT_SCALAR(feature_json, '$.seller_country_name') AS Store_Country,
    JSON_EXTRACT_SCALAR(feature_json, '$.uwcompany_partyname_fullname') AS UwCompany,
    JSON_EXTRACT_SCALAR(feature_json, '$.meta_load_dts') AS meta_load_dts,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_partyname_fullname') AS organization_partyname_fullname,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_parentorg_partyname_fullname') AS Organization,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_parentorg_parentorganization_ext') AS Parent_Organization,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_parentorg_tier') AS Partner_Segment,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_paymenttype') AS Payment_Type,
    JSON_EXTRACT_SCALAR(feature_json, '$.policyperiod_insuranceagreement_clientpremium') AS Client_Premium,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_partyname_id') AS organization_partyname_id,
    JSON_EXTRACT_SCALAR(feature_json, '$.organization_parentorg_partyname_id') AS organization_parentorg_partyname_id
  FROM sdp.sales_affinity.int_sales_activity
), transformedType AS (
  SELECT
    activity_id,
    ts, /* ,ts */
    Product,
    Activity,
    Anonymous_Product_Id,
    Revenue_Impact,
    Activity_Occurrence,
    FROM_ISO8601_TIMESTAMP(activity_repeated_at)::TIMESTAMP(6) AS Activity_Repeated_At, /* ,activity_repeated_at AS Activity Repeated At */
    Policy_Number,
    Sales_Date::TIMESTAMP(6) AS Sales_Date,
    YEAR(Sales_Date::TIMESTAMP(6)) AS Sales_Date_Year,
    CONCAT(
      YEAR(Sales_Date::TIMESTAMP(6))::VARCHAR(4),
      LPAD(MONTH(Sales_Date::TIMESTAMP(6))::VARCHAR(2), 2, '0')
    ) AS Sales_Date_Year_Month,
    Policy_Type,
    Term_Type,
    Term_Version,
    Winsure_Policy_Key,
    Winsure_Contract_Number,
    FROM_ISO8601_TIMESTAMP(Term_Effective_Start_Date)::TIMESTAMP(6) AS Term_Effective_Start_Date,
    FROM_ISO8601_TIMESTAMP(Term_Effective_End_Date)::TIMESTAMP(6) AS Term_Effective_End_Date,
    FROM_ISO8601_TIMESTAMP(Period_Effective_Start_Date)::TIMESTAMP(6) AS Period_Effective_Start_Date,
    FROM_ISO8601_TIMESTAMP(Period_Effective_End_Date)::TIMESTAMP(6) AS Period_Effective_End_Date,
    Period_Number,
    Renewal_Indicator,
    Period_Type,
    Period_Version,
    Policy_Status_Code,
    Policy_Status_Name,
    Policy_Status_Reason,
    Reference_Number,
    Item_Description,
    Item_Code,
    coverage_txmetasourceeventtime,
    Item_Coverage,
    Product_Name,
    Product_Version,
    Line_Of_Business,
    Product_Category,
    COALESCE(Brand_Name, 'No Brand') AS Brand_Name,
    Store,
    Store_Country,
    UwCompany AS Underwriting_Company,
    meta_load_dts,
    organization_partyname_fullname,
    Organization,
    Parent_Organization,
    CASE
      WHEN Partner_Segment = '10002'
      THEN 'B'
      WHEN Partner_Segment = '10003'
      THEN 'C'
      WHEN Partner_Segment = '10007'
      THEN 'D'
      ELSE Partner_Segment
    END AS Partner_Segment,
    Payment_Type,
    FORMAT('%.2f', COALESCE(Client_Premium::DOUBLE, 0.0)) AS Client_Premium,
    organization_partyname_id,
    organization_parentorg_partyname_id
  FROM base
), newPartner AS (
  SELECT
    YEAR(MIN(ts)) AS New_Partner,
    organization_partyname_fullname,
    Organization
  FROM transformedType
  GROUP BY
    organization_partyname_fullname,
    Organization
), newProduct AS (
  SELECT
    YEAR(MIN(ts)) AS New_Product,
    organization_partyname_fullname,
    Reference_Number,
    Item_Code
  FROM transformedType
  GROUP BY
    Reference_Number,
    Item_Code,
    organization_partyname_fullname
)
SELECT DISTINCT
  activity_id::VARCHAR AS id,
  activity_id::VARCHAR,
  ts::VARCHAR,
  Product::VARCHAR,
  Activity::VARCHAR,
  Anonymous_Product_Id::VARCHAR,
  Revenue_Impact::VARCHAR,
  Activity_Occurrence::VARCHAR,
  Activity_Repeated_At::VARCHAR,
  Policy_Number::VARCHAR,
  Sales_Date::VARCHAR,
  Sales_Date_Year::VARCHAR,
  Sales_Date_Year_Month::VARCHAR,
  Policy_Type::VARCHAR,
  Term_Type::VARCHAR,
  Term_Version::VARCHAR,
  Winsure_Policy_Key::VARCHAR,
  Winsure_Contract_Number::VARCHAR,
  Term_Effective_Start_Date::VARCHAR,
  Term_Effective_End_Date::VARCHAR,
  Period_Effective_Start_Date::VARCHAR,
  Period_Effective_End_Date::VARCHAR,
  Period_Number::VARCHAR,
  Renewal_Indicator::VARCHAR,
  Period_Type::VARCHAR,
  Period_Version::VARCHAR,
  Policy_Status_Code::VARCHAR,
  Policy_Status_Name::VARCHAR,
  Policy_Status_Reason::VARCHAR,
  transformedType.Reference_Number::VARCHAR,
  Item_Description::VARCHAR,
  transformedType.Item_Code::VARCHAR,
  coverage_txmetasourceeventtime::VARCHAR,
  Item_Coverage::VARCHAR,
  Product_Name::VARCHAR,
  Product_Version::VARCHAR,
  Line_Of_Business::VARCHAR,
  Product_Category::VARCHAR,
  Brand_Name::VARCHAR,
  Store::VARCHAR,
  Store_Country::VARCHAR,
  Underwriting_Company::VARCHAR,
  meta_load_dts::VARCHAR,
  transformedType.organization_partyname_fullname::VARCHAR,
  transformedType.Organization::VARCHAR,
  Parent_Organization::VARCHAR,
  Partner_Segment::VARCHAR,
  Payment_Type::VARCHAR,
  newPartner.New_Partner::VARCHAR,
  newProduct.New_Product::VARCHAR,
  Client_Premium::VARCHAR,
  organization_partyname_id::VARCHAR,
  organization_parentorg_partyname_id::VARCHAR
FROM transformedType
LEFT JOIN newPartner
  ON transformedType.organization_partyname_fullname = newPartner.organization_partyname_fullname
LEFT JOIN newProduct
  ON transformedType.Item_Code = newProduct.Item_Code
  AND transformedType.Reference_Number = newProduct.Reference_Number
