CREATE VIEW blue.dbo.jt_insuranceagreement_premium SECURITY DEFINER AS
SELECT
  a insuranceagreement
, b premium
, *
FROM
  blue.dbo._mn_176675442;


CREATE VIEW blue.dbo.jt_party_txsocialsecuritynumber SECURITY DEFINER AS
SELECT
  a party
, b txsocialsecuritynumber
, *
FROM
  blue.dbo._mn_55249192;

CREATE VIEW blue.dbo.jt_insuranceagreement_txagreementidentifier SECURITY DEFINER AS
SELECT
  a insuranceagreement
, b txagreementidentifier
, *
FROM
  blue.dbo._mn_194142844;


CREATE VIEW blue.dbo.jt_claim_txclaimidentifier SECURITY DEFINER AS
SELECT
  a claim
, b txclaimidentifier
, *
FROM
  blue.dbo._mn_34615714;

CREATE VIEW blue.dbo.jt_claim_claimgrouping SECURITY DEFINER AS
SELECT
  a claim
, b claimgrouping
, *
FROM
  blue.dbo._mn_205630485;

  CREATE VIEW blue.dbo.jt_assignedidentifier_party SECURITY DEFINER AS
SELECT
  a assignedidentifier
, b party
, *
FROM
  blue.dbo._mn_170928076;
