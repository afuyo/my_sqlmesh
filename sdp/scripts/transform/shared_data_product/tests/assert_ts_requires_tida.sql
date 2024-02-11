-- Test: TS% Requires TIDA Activity
--
-- This test ensures that for every record in the 'TxInsuranceAgreementAdministrativeActivity' table
-- with an activity of type 'TS%', there exists another record for the same Insurance Agreement with
-- an activity of type 'TIDA'. In other words, any Insurance Agreement that has a 'TS%' activity
-- should also have a 'TIDA' activity.
--
-- The test works by:
-- 1. Creating a CTE of all 'TIDA' activities.
-- 2. Creating another CTE of all 'TS%' activities.
-- 3. Left joining the 'TS%' activities with 'TIDA' activities on the insurance agreement ID.
-- 4. Filtering out any 'TS%' activities that do not have a corresponding 'TIDA' activity.
-- 5. Counting any mismatches.
-- If the count is 0, the test passes. If the count is greater than 0, the test fails.

WITH tida AS (
    -- CTE for all Insurance Agreements with a 'TIDA' activity
    SELECT
        insuranceagreement_subjectid
    FROM {{ ref('stg_txagreementadministrativeactivity') }}
    WHERE typename = 'TIDA'
),
ts AS (
    -- CTE for all Insurance Agreements with a 'TS%' activity
    SELECT
        insuranceagreement_subjectid
    FROM {{ ref('stg_txagreementadministrativeactivity') }}
    WHERE typename like 'TS%'
),

mismatches AS (
    -- Left join 'TS%' activities with 'TIDA' activities and filter for missing 'TIDA' activities
    SELECT
        tida.insuranceagreement_subjectid
    FROM ts
    LEFT JOIN tida
        ON tida.insuranceagreement_subjectid = ts.insuranceagreement_subjectid
    WHERE tida.insuranceagreement_subjectid IS NULL
)

SELECT
    *
FROM mismatches
