
select {{dbt_utils.star(from=ref('enr_insuranceagreement'), except=['invocation_id','invocation_dts'])}}
from {{ ref('enr_insuranceagreement') }}
