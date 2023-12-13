# `generate_enr_hist_view` Jinja Macro Documentation

## Overview
The `generate_enr_hist_view` macro is designed to produce a Type 2 Slowly Changing Dimension (SCD) view on top of a staging table in a data warehouse. The macro generates an enriched history view, preserving historical data by utilizing system timestamps to determine data validity periods.

## Inputs
- **`table_`**:
  - **Description**: The name of the staging table on which the history view is to be built.

- **`partition_key_`**:
  - **Description**: The key column used for partitioning and determining order in the window function.

## Stages
1. **`source`**:
    - **Purpose**: Extract all records from the specified staging table.
    - **SQL**:
      ```sql
      select * from {{ref('stg_'+table_)}}
      ```

2. **`staging`**:
    - **Purpose**: Determine the starting validity timestamp (`meta_valid_from_dts`) for each record using `meta_load_dts`.
    - **SQL**:
      ```sql
      select
      source.*
      ,meta_load_dts as meta_valid_from_dts
      from source
      ```

3. **`historized`**:
    - **Purpose**: Determine the end validity timestamp (`meta_valid_to_dts`) using a window function.
    - **SQL**:
      ```sql
      select
      *
      ,lag(meta_valid_from_dts) over (partition by {{partition_key_}} order by meta_valid_from_dts desc) as meta_valid_to_dts
      from staging
      ```


## Output
The macro outputs records from the specified table with two additional metadata columns:
- **`meta_valid_from_dts`**: Starting point of the record's validity.
- **`meta_valid_to_dts`**: Ending point of the record's validity.

## Notes
- The macro uses a window function (`lag`) to achieve SCD Type 2 logic. Ensure that the underlying data warehouse supports such window functions.
- The macro expects the staging table to have a `meta_load_dts` column. Ensure that the input staging table adheres to this structure.
