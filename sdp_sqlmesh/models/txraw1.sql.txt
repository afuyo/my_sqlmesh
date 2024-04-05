MODEL (
  name sqlmesh_example.txraw1,
  kind FULL,
  grain id,
);

select *
from iceberg.dbo.txraw
where id = 'TOSCA.HC:16056305181316960657';