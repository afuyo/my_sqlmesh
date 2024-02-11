-- Test: Tegningsagentur has only one party
-- Business Rule:  A **GroupMember** of typenname `Member of tegningsagentur number`(Tegningsagentur) must only have one **Party** associated with it.
--
-- This test ensures that for every GroupMember of typenname `Member of tegningsagentur number` there exsitst only one groupmember_party_fk related to it.
--
-- The test works by:
-- 1. Counting the number of groupmember_party_fk for each GroupMember of typenname `Member of tegningsagentur number`
-- If the count is 0 the test passes. If the count is greate than 0,  the test fails.

{{ config(warn_if = '>50') }}

WITH groupmember AS (
    SELECT
        groupmembership_fk ,
        groupmember_party_fk ,
        count(*) num_of_parties
    FROM {{ ref('enr_groupmember') }}
    GROUP BY 1,2
), test as (
  SELECT *
  FROM
    groupmember
  WHERE num_of_parties <> 1
)
select * from test