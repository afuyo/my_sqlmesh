MODEL (
  name agreement.enr_insuranceagreement2,
  kind VIEW
);

@DEF(prefix, 'insuranceagreement_');

select 
    @prefix_columns(iceberg.agreement.stg_insuranceagreement, @prefix),
    meta_load_dts,
from
    iceberg.agreement.stg_insuranceagreement