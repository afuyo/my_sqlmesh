# Overview

This script is used for automating the creation of DBT models based on metadata specified in a CSV file. The metadata includes information such as the table name, configuration, whether historization is required, and the partition key. The script generates two types of models:

1. **Enriched View Model**: This model is generated for all tables listed in the CSV file.
2. **Enriched Historized View Model**: This model is generated only for tables where historization is required, indicated by "Y" in the 'historized' column of the CSV file.

The script performs the following steps:

1. **Importing Libraries**: Import necessary Python libraries.
2. **Setting Project Paths**: Determine the project's root path and ensure that 'dbt_project.yml' exists.
3. **Parsing Command-Line Arguments**: Expect two arguments - the path to the staging CSV file and the path for the enriched model files.
4. **Loading CSV Metadata**: Load table metadata from the provided CSV file and fill any empty values with default values.
5. **Generating DBT Models**: For each row in the CSV file, generate an enriched view model. If historization is required, additionally generate an enriched historized view model. Save models as .sql files in the specified directory.
6. **Completion Message**: Print a completion message once all models are generated.

To use this script, run it from the command line, providing the path to the staging CSV file and the path for the enriched model files as arguments.
### **Metadata CSV Structure:**

The CSV file should have the following columns:

- `tab_name`: Name of the table.
- `config`: The materialization strategy for the DBT model. If not provided, the default value is `view`.
- `historized`:  Flag 'Y' or 'N' to indicate if an enriched historized view model should be generated. The default value is `N`.
- `partition_key`:  The column used as a partition key for the enriched historized model. The default value is `id`.
