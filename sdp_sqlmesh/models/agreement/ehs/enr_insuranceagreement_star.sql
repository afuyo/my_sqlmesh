MODEL (
  name agreement.enr_insuranceagreement_star,
  kind VIEW
);


select 
    @STAR(iceberg.agreement.stg_insuranceagreement,stg_insuranceagreement,[meta_load_dts],'insuranceagreement_',''),
    meta_load_dts,
from
    iceberg.agreement.stg_insuranceagreement