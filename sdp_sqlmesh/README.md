## RHS layer
We follow the same pattern as previously and generate models from python script [generate_rhs.py](/sdp_sqlmesh/scripts/generate_rhs.py) based on metadata defined in `staging_tables.csv`

## EHS layer
Here we can utilize predefined `@STAR` macro so we can drop jinja macros we've used in dbt.  
There are however a coupld of PR we need to keep an eye on and used the workaround until then. 
- https://github.com/TobikoData/sqlmesh/pull/2520/files (make use of kwargs)
- https://github.com/TobikoData/sqlmesh/pull/2518 (skip cast if not required)

The workaraound: 
- run `sqlmesh create_external_models` - this will create `schema.yaml` based on the source table, but also adds ability to do kwargs skipping optional arguments and creates necessary metadata
- define renaming part `@STAR(iceberg.agreement.stg_insuranceagreement,stg_insuranceagreement,[],'insuranceagreement_','')`

The result will be something like this: 
```
....
CAST("stg_insuranceagreement"."kafka_topic" AS VARCHAR) AS "insuranceagreement_kafka_topic", CAST("stg_insuranceagreement"."meta_load_dts" AS TIMESTAMP(6)) AS "insuranceagreement_meta_load_dts", CAST("stg_insuranceagreement"."invocation_id" AS VARCHAR) AS "insuranceagreement_invocation_id", CAST("stg_insuranceagreement"."invocation_ts" AS TIMESTAMP(6)) AS "insuranceagreement_invocation_ts" FROM "iceberg"."sqlmesh__agreement"."agreement__stg_insuranceagreement__3462752366" AS "stg_insuranceagreement"
```
Unfortunaly documenation is a bit nebulous atm, (@STAR macro)(https://sqlmesh.readthedocs.io/en/stable/concepts/macros/sqlmesh_macros/#star)

Another way could be to simply use this macro
```
@macro()
def prefix_columns(evaluator, model_name, prefix):
    prefix = prefix.name
    renamed_projections = []

    # The following converts `model_name`, which is a SQLGlot expression, into a lookup key,
    # assuming that it does not contain quotes. If it did, we would have to generate SQL for
    # each part of `model_name` separately and then concatenate these parts, because in that
    # case `model_name.sql()` would produce an invalid lookup key.
    model_name_sql = model_name.sql()

    for name in evaluator.columns_to_types(model_name_sql):
        new_name = prefix + name
        renamed_projections.append(exp.column(name).as_(new_name))

    return renamed_projections
```

Use it in the model

```
@DEF(prefix, 'insuranceagreement_');

select 
    @prefix_columns(iceberg.agreement.stg_insuranceagreement, @prefix),
    meta_load_dts,
from
    iceberg.agreement.stg_insuranceagreement
```

Either way, it is way more convenienent compared to the way we managed this with dbt. 