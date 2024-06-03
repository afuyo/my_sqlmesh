## Documentation for the `generate_incremental_models.py` Script

### **Overview:**

The `generate_incremental_models.py` script automates the creation of incremental staging dbt models. These models are generated based on metadata provided in a CSV file and utilize the `generate_max_staging` dbt Jinja macro.

### **Pre-requisites:**


1. The metadata CSV file

### **Metadata CSV Structure:**

The CSV file should have the following columns:
- `tab_name`: Name of the table.
- `window`: Boolean (True/False) to indicate the usage of window functions for deduplication.(default: false)
- `predicate`: Conditions to filter data from the source table.(default: 1=1)
- `dedup`: Flag 'Y' or 'N' to indicate if deduplication should be applied.(default: N)
- `columns`: List of columns that should be selected and used for the `GROUP BY` clause.

**For example:**

|tab_name          |window|predicate|dedup|columns                                                                                                                                                                                                                                                            |
|------------------|------|---------|-----|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|insuranceagreement|      |         |Y    |[ 'version' ,'productspecification_isbasedonspecificationid','txmetastarteventtime','effectiveperiodstart','effectiveperiodend','txmetasourcekey','id','creationdatetime','identifier','txmetasource','txtypecode','txglobaltypename','typename','kafka_partition']|


### **How the Script Works:**

The script reads the CSV file and populates empty values in the table information with default values.
For each staging table, it generates dbt model files based on whether deduplication is required or not.

Generated model files are written to the specified staging_model_path directory.
It takes two command-line arguments:

Arguments:
- **csv_path (str):** Path to the CSV file containing metadata.
- **staging_model_path (str):** Path to the directory where the staging model files will be generated.


### **Execution:**

 `python generate_inc_models.py "data/Agreement/staging_tables2.csv" "models/workspace/test" `

### **Notes:**

- The models have the `incremental` materialization and are partitioned by `kafka_partition`.
- The `unique_key` is set to the `id` column.
- The models use the `merge` incremental strategy.
- When the `dedup` column in the metadata has the value 'Y', the script uses the `generate_max_staging` macro; otherwise, it falls back to the generic `generate_staging` macro (not shown in the provided script).
