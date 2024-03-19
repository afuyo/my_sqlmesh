MODEL (
  name sqlmesh_example.agr,
  kind FULL,
  cron '@daily',
  grain txagreementidentifier,
);

with base as (
select
  txagreementidentifier,
  count(*) as cnt,
from
  iceberg.sdp.stg_jt_insuranceagreement_txagreementidentifier
group by 1 having count(*) > 1
), tst as (

select
  base.txagreementidentifier,
  base.cnt,
  t.kafka_timestamp,
from  base
left join iceberg.sdp.stg_txagreementidentifier t
on base.txagreementidentifier = t.id
) select * from tst

