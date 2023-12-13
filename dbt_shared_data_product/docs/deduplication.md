### Deduplication
Deduplication is fully automated and is done using the `generate_max_staging` macro([here](./macros/generate_max_staging.md)).  For incremental dbt models use `generate_inc_models.py` [here](./codegen/generate_inc_models.md). It performs data deduplication using a combination of the `MAX` function and, if specified, window functions. The macro is optimized for scenarios where analytical window functions are only used as a last resort.

1. **Define csv file with metadata**. ([here](../scripts/codegen/generate_inc_models.md#metadata-csv-structure))

As bare miniumum it looks like this:
```csv
tab_name,window,predicate,dedup,columns
insuranceagreement,,,Y,"[ 'version' ,'productspecification_isbasedonspecificationid','txmetastarteventtime','effectiveperiodstart','effectiveperiodend','txmetasourcekey','id','creationdatetime','identifier','txmetasource','txtypecode','txglobaltypename','typename','kafka_partition']"

```
2. **Execute `generate_inc_models.py`** [here](../scripts/codegen/generate_inc_models.md#execution) to generate incremental models.
eg., the command below will read the metadata file `staging_tables2.csv` and generate incremental model `f"stg_{tab_name}.sql"` in `models/agreement/rhs` folder.
```bash
python generate_inc_models.py "data/Agreement/staging_tables2.csv" "models/agreement/rhs"
```