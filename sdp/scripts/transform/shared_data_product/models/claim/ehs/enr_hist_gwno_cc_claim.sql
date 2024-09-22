with source as (
select * from {{ ref('stg_hist_gwno_cc_claim') }}
where retired = 0

),
staging as(
select
    *,
    meta_load_dts as meta_valid_from_dts
from
    source
),
historized as (
select
     *
    ,lead(meta_valid_from_dts) over (partition by id order by meta_valid_from_dts, kafka_offset desc) as meta_valid_to_dts

from
    staging
),
final as (
  select
   *
  from
  historized
)
 select
   *
 from
   final
