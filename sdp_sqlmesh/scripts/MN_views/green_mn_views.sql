CREATE VIEW green.dbo.jt_insuranceagreement_premium SECURITY DEFINER AS
SELECT
  a insuranceagreement
, b premium
, *
FROM
  green.dbo._mn_176675442;


CREATE VIEW green.dbo.jt_party_txsocialsecuritynumber SECURITY DEFINER AS
SELECT
  a party
, b txsocialsecuritynumber
, *
FROM
  green.dbo._mn_55249192;

CREATE VIEW green.dbo.jt_insuranceagreement_txagreementidentifier SECURITY DEFINER AS
SELECT
  a insuranceagreement
, b txagreementidentifier
, *
FROM
  green.dbo._mn_194142844;


CREATE VIEW green.dbo.jt_claim_txclaimidentifier SECURITY DEFINER AS
SELECT
  a claim
, b txclaimidentifier
, *
FROM
  green.dbo._mn_34615714;

CREATE VIEW green.dbo.jt_claim_claimgrouping SECURITY DEFINER AS
SELECT
  a claim
, b claimgrouping
, *
FROM
  green.dbo._mn_205630485;

  CREATE VIEW green.dbo.jt_assignedidentifier_party SECURITY DEFINER AS
SELECT
  a assignedidentifier
, b party
, *
FROM
  green.dbo._mn_170928076;
