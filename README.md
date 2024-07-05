# Introduction 

Bi Factory is a internally developed tool for data analytics that gives data consumers a lot of flexibility as well as responsiblity for data quality, security,privacy, integrity, regulatory compliance, and governace. This leads to reduntant tasks and varied soluitons. 

**- Problem:** There is the need to balance the autonomy provided by BI Factory with reducing repetitive tasks and regarding control over data managment.

**- Solution:** Solution presented in this repo is to implement a modern dataplatform in a monorepo to facilitate code reuse, collaboration and knowledge sharing, combined with automation. 

## Core ideas
We have gahtered a few new as well as old ideas to guide us during the implementation process. The goal is to create a platform that balances autonmy and decentralization with collaboration and shared best practices. 

The main ideas are : 
- The core idea is data centric approach to building data products guided by rigouruos separation of DWH conerns(Non-volatile, time variant, integrated and subject orinted) [read more](https://gitlab.devops.prdroot.net/service/dwh/edh/common-definitions-edh20/-/blob/master/common-definitions-framework/README.md?ref_type=heads#a1-rigorous-separation-of-dwh-concerns)
- DataOps mindset when building Datat Products(DEVOPS+AGILE+SPC) [read more](https://gitlab.devops.prdroot.net/service/dwh/edh/common-definitions-edh20/-/tree/master/common-definitions-framework?ref_type=heads#why)
- Active Metadata [read more](https://gitlab.devops.prdroot.net/service/dwh/edh/common-definitions-edh20/-/tree/master/common-definitions-framework?ref_type=heads#why)
- Supply chain ideas applied to data. 

## Getting Started
In this repo we've chosen to use SQLMesh as transformation tool when building data products. 
SQLMesh is a data transformation framework designed to simplify the development and management of data pipelines. It offers a flexible architecture that supports version control, testing, and deployment of SQL-based workflows. SQLMesh helps ensure data quality and consistency by automating the maintenance of dependencies, scheduling, and monitoring of data transformation jobs.

If you not familiar with SQLMesh, 

- [Is It Time To Move From dbt to SQLMesh?](https://kestra.io/blogs/2024-02-28-dbt-or-sqlmesh)
- [SQLMesh for dbt Users](https://tobikodata.com/sqlmesh_for_dbt_1.html)

as well as getting some hands on experience:
- [SQL Mesh Quickstart](https://sqlmesh.readthedocs.io/en/stable/quick_start/)
- [SQL Mesh examples](https://github.com/TobikoData/sqlmesh-examples) a reop which contains more advanced topics that can be executed locally on duckdb and jupyter notebooks.

## Development

SQLMesh introduces a concept of environments which are isolated namespasces that allow you to test and preview your changes, without disturbing anyone.

To create or update a development environment provide a custom name, e.g. `t01armr_dev` as an arguement like this:

`sqlmesh plan t01armr_dev`

Applying the plan to prod will normally be a virtual update, poiniting virtual layer(views) to the correct version of physical table. 
However, `sqlmesh plan` command wich does just that will not be applied from the local branch but rather as part of merge request(MR). 

We'd like to follow trunk based development model, which means single branch, small incremental changes and frequent merges. 

By applying the plan through the merge request we strive towards secure collaboration, risk reduction but maximal autonomy. This was a subject of architectural decision record[ for details see ADR0001](https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects/shared-data-product/-/blob/master/shared_data_product/docs/adrs/0002-centralized-plan-execution-in-sqlmesh.md?ref_type=heads)

After the changes has gone through peer review from the members of your team/domain, the gitlab runner will perform the MR. It will execute `format` command to ensure code standards and `plan` to apply the virutal update. 

`sqlmesh format`

`sqlmesh plan`

## Create RHS layer
RHS, Raw Historize Layer, stores all the raw data and history of changes as it looks in the source eg. Tryg360. We are currently only taking care of the deduplication. Generation of this layer is fully automated and metadata driven. 

1. In order to create RHS layer you need to create or add metadata. If not alerady present you will need to add the source table csv file. For `agreement` domain you would need to add the table to `agreement\rhs_tables.csv` and so on: 

```
scripts/
├── codegen/
│   ├── metadata/
│   │   ├── agreement/
│   │   │   └── rhs_tables.csv
│   │   ├── claim/
│   │   │   └── rhs_tables.csv
│   │   └── party/
│   │       └── rhs_tables.csv
│   ├── integrated/
│   └── generate_rhs.py
```

2. The CSV file should have the following columns:
- `tab_name`: Name of the table.
- `predicate`: Conditions to filter data from the source table.(default: 1=1)
- `dedup`: Flag 'Y' or 'N' to indicate if deduplication should be applied.(default: N)
- `columns`: List of columns that should be selected and used for partitionig `GROUP BY` clause. (id, kafka_partition)
- `unique_key`: List of columns that should be used for the `ON` clause in the `MERGE` statement.(default: 'id') e.g., for jt_insuranceagreement_premium: "['premium','insuranceagreement']"
- `domain` : ACORD domain name the table belongs to eg. agreement, party, claim...

For example: 

```csv
tab_name,predicate,dedup,column,unique_key,domain
insuranceagreement," typename not in ('MASTER') ",Y,"[id,kafka_partition]",,agreement
coverage,,Y,"[id,kafka_partition]",,agreement
coveragespecification,,Y,"[id,kafka_partition]",,agreement
insuranceagreementstatus,,Y,"[id,kafka_partition]",,agreement
jt_insuranceagreement_premium,,Y,"[premium,insuranceagreement,kafka_partition]","premium,insuranceagreement",agreement

```

```
## Example tables in agreement domain

| tab_name                       | predicate                           | dedup | column                               | unique_key            | domain    |
|--------------------------------|-------------------------------------|-------|--------------------------------------|-----------------------|-----------|
| insuranceagreement             | " typename not in ('MASTER') "      | Y     | "[id,kafka_partition]"               |                       | agreement |
| coverage                       |                                     | Y     | "[id,kafka_partition]"               |                       | agreement |
| coveragespecification          |                                     | Y     | "[id,kafka_partition]"               |                       | agreement |
| insuranceagreementstatus       |                                     | Y     | "[id,kafka_partition]"               |                       | agreement |
| jt_insuranceagreement_premium  |                                     | Y     | "[premium,insuranceagreement,kafka_partition]" | "premium,insuranceagreement" | agreement |

```
3. In the last step we will execute Python script `generate_rhs.py` with two arguments: 
- csv_path (str): Path to the CSV file containing staging table information.
- rhs_model_path (str): Path to the directory where the rhs models files will be generated.`

For example: 
`python generate_rhs.py metadata/agreement/rhs_tables.csv models/agreement/rhs`

The script will create a model e.g., `stg_insuranceagreement.sql` a deduplicated version of `insuranceagreement`

Example
<details>
<summary>Click to expand/collapse</summary>

```sql
-- This file has been autogenerated by scripts/generate_rhs.py 

     MODEL (
     name  agreement.stg_insuranceagreement,
     kind INCREMENTAL_BY_UNIQUE_KEY (
        unique_key [id],
        batch_size 360,
        ),
    start '2020-06-01',
    cron '@daily',
    grain (id),
    depends_on [agreement.stg_insuranceagreement],
    partitioned_by day(meta_load_dts)
     );


@DEF(filter_ ,    typename not in ('MASTER') );
@DEf(column_ , [id,kafka_partition]);


with base as (
select 
   *,
   cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) as meta_load_dts,
from 
    iceberg.dbo.insuranceagreement dedup_sub
where 
   cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) between @start_dt and @end_dt
and  
    @filter_
and 
    dedup_sub.kafka_offset =
    (

        select 
            max(kafka_offset) as kafka_offset
        from
            iceberg.dbo.insuranceagreement dedup_at 
        where
            cast(from_unixtime(kafka_timestamp/1000) as timestamp(6)) between @start_dt and @end_dt
        and 
            @generate_dedup_where_clause(@column_)
        and 
           @filter_
        group by 
           @EACH(@column_, x->x) 

    ) 
        ) 
    select 
        base.*,
        @generate_invocation_id(insuranceagreement) as invocation_id,
        cast(@generate_invocation_ts() as timestamp(6)) as invocation_ts,
    from base

```
</details>

Here we also organize folder structure acording to ACORD data domains and  business capabilities. This will also translate to schema names in Trino. 

```
models/
├── agreement/
├── claim/
├── claims_lifecycle_management/
├── finance/
├── party/
├── sales/

```

## Create EHS Layer
This where we'd like to handle business validity timeline and schema or schema evolution. This layer is virtual, creating views on top of RHS table and handles following concerns:

- decoupling from integration layer
- rule based automaton
- fast delivery, first consumable product
- simple PIT construction possibilities

Currently we use only rule, which is prefixing column names with ACORD table name eg `id` converts to `insurancagreement_id`. 

1. In order to create this layer we need to run `generate_enr.py` script located in `<project_root>/scripts/codegen` and reusing the same csv file as in the previous step.
The script takes two arguments: 
- csv_path (str): Path to the CSV file containing enriched view information.
- enriched_model_path (str): Path to the directory where the enriched model files will be generated.

 `python generate_enr.py metadata/agreement/rhs_tables.csv models/agreement/ehs` 

 Example
 <details>
 <summary>Click to expand/collapse</summary>

 ``` 
 -- This file has been autogenerated by scripts/codegen/generate_enr.py 

    MODEL (
       name agreement.enr_insuranceagreement,
         kind VIEW
        );




@DEF(prefix, 'insuranceagreement_');

   select 
        @prefix_columns(iceberg.agreement.enr_insuranceagreement, @prefix),
        meta_load_dts,
    from
        iceberg.agreement.stg_insuranceagreement
 ```

 </details>


## Create Integrated Layer
Complexity of automation increaseses slightly in this layer but we'd stil like to fall back on metadata here. Potentially, organically developing towards Enterprise Metadata Model. 

In the first step we will simply create mapping from ACORD data model to business domains concepts eg., Customer, Seller, Product or Product Agreement. 
Based on the input metadata, currently yaml, we will generate SQLMesh models.  

1. First we will create metadata layer, by executing `create_metadata_layer.py`. It will use connection details from `config.yaml` and gather information from 
`iceberg.information_schema.columns` on all the EHS tables. 

`python create_meatadata_layer.py`

2. Next we need to define the mapping for our business concept. It will be a graph that then will translated into AST using SQLGlot library in SQLMesh. For time beeing we will be doing it by simply using yaml files.

Example, this how we define Seller.
 <details>
 <summary>Click to expand/collapse</summary>
```
version: 2
models:
  - name: enr_partyroleinagreement
    meta:
      hidden: false
      joins:
        - to: enr_group
          type: left #inner, left, right, full
          join_on: #allows for multiple columns
            - from_field: enr_partyroleinagreement.playingpartypartykey
              exp: '=' #optional; default '='; '=','<>'
              to_field: enr_group.group_party_fk
            #optional; default 'AND'; 'AND', 'OR' 'NOT'; TODO: grouping
        - to: enr_groupmember
          type: left
          join_on:
            - from_field: enr_group.group_id
              exp: '='
              to_field: enr_groupmember.groupmembership_fk
        - to: enr_partyname
          type: left
          join_on:
            - from_field: enr_groupmember.groupmember_party_fk
              exp: '='
              to_field: enr_partyname.partyname_id
      predicate:
        - field: enr_partyroleinagreement.partyroleinagreementkind
          exp: '=' #optional; default '='; '=','<>','>','>'
          value: "'Seller'"
          optional: 'AND'
        - field: enr_partyroleinagreement.partyroleinagreementkind
          exp: '<>' #optional; default '='; '=','<>','>','>'
          value: "'Forsikringstager'"
          optional: ''
```

 </details>

 ![seller](../shared_data_product/docs/domain/sales/diagrams/seller.svg)
