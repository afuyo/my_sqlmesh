MODEL (
  name agreement.t1,
  kind FULL
);

SELECT
  *
FROM sdp.agreement.ehs_tosca_policy1
WHERE
  forsident = '6055003903894' AND policevariantident <> '16053371707154307986'
