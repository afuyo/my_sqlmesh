<<<<<<< HEAD



To make a package out of `metadatautils` and install it, follow these steps:

1. **Structure Your Package**: Organize your `metadatautils` directory with an appropriate structure. A simple structure might look like this:

```
metadatautils/
  ├── metadatautils/
  │   ├── __init__.py
  │   └── modelmetadata.py
  └── setup.py
```

2. **Create `__init__.py`**: This file can be empty but it indicates that the directory should be considered a Python package.

3. **Write `setup.py`**: This file contains package information and setup instructions. Here's a basic example:

```python
from setuptools import setup, find_packages

setup(
    name='metadatautils',
    version='0.1',
    packages=find_packages(),
    description='A utility package for model metadata',
    author='Your Name',
    author_email='your.email@example.com',
    keywords=['metadata', 'models'],
    install_requires=[
        # Any dependencies, e.g., 'numpy>=1.18.1',
    ],
)
```

4. **Build Your Package**: Navigate to the root directory of your package (`metadatautils/`) in your terminal and run:

```shell
python setup.py sdist bdist_wheel
```

This command generates distribution archives in the `dist` directory.

5. **Install Your Package Locally**: Still in the root directory of your package, you can install it locally using pip:

```shell
pip install .
```

Or, if you want to install the package using the distribution file:

```shell
pip install dist/metadatautils-0.1-py3-none-any.whl
```

Replace `metadatautils-0.1-py3-none-any.whl` with the actual name of the wheel file generated in the `dist` directory.

6. **Optional - Publish to PyPI**: If you want your package to be installable by anyone via `pip install metadatautils`, you'll need to publish it to the Python Package Index (PyPI). First, register an account on [PyPI](https://pypi.org/), and then use `twine` to upload your package:

```shell
pip install twine
twine upload dist/*
```

You'll be prompted for your PyPI username and password. Once uploaded, your package will be publicly available on PyPI.

Remember to replace placeholders like `Your Name` and `your.email@example.com` with your actual information.


POETRY

To manage a project named `metadatautils` with Poetry, you would define its configuration in the `pyproject.toml` file, rather than using a [`setup.py`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FC%3A%2Fgitlab%2F67-integrated-codegen%2Fshared-data-product%2Fsdp_sqlmesh%2Fmetadatautils%2Fsetup.py%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%5D "c:\gitlab\67-integrated-codegen\shared-data-product\sdp_sqlmesh\metadatautils\setup.py") file as with setuptools. Here's how the `pyproject.toml` for `metadatautils` might look, including some common metadata fields:

```toml
[tool.poetry]
name = "metadatautils"
version = "0.1.0"
description = "A utility library for handling metadata"
authors = ["Your Name <you@example.com>"]
license = "MIT"

# Define Python version compatibility
[tool.poetry.dependencies]
python = "^3.7"

# Development dependencies can include linters, testing libraries, etc.
[tool.poetry.dev-dependencies]
pytest = "^6.2"

# If your package is intended to be used as a CLI, you can define entry points like so:
[tool.poetry.scripts]
metadata-cli = "metadatautils.cli:main"
```

This `pyproject.toml` file does the following:

- Specifies the package name (`metadatautils`), version, description, authors, and license.
- Sets the Python version compatibility. Here, it's compatible with Python versions 3.7 and above.
- Adds `pytest` as a development dependency for testing.
- Optionally, if `metadatautils` includes a command-line interface (CLI), it defines an entry point for it. This means you can run a command named `metadata-cli` in the terminal to execute the `main` function in the `metadatautils.cli` module.

To work with this configuration, you would use Poetry commands to manage dependencies, package the project, and publish it, among other tasks. For instance, to add a new package dependency:

```shell
poetry add some-dependency
```

Or to install all dependencies as specified in `pyproject.toml`:

```shell
poetry install
```

This approach centralizes project configuration and dependency management in a single file, simplifying the process compared to traditional `setup.py`-based setups.
=======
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

### Rrerequisites

Install metadatautils package

From the root of the project change to `metadautils` directory

`cd medatautils`

Run this command to set up the package:

`python setup.py sdist bdist_wheel `

Install the package:

`pip install .`

Follow these steps to define mappings metadata.

1. First we will create metadata layer, by executing `create_metadata_layer.py`. It will use connection details from `config.yaml` and gather information from 
`iceberg.information_schema.columns` on all the EHS tables. 

`python create_meatadata_layer.py`

2. Next we need to define the mapping for our business concept. It will be a graph that then will translated into AST using SQLGlot library in SQLMesh. For time beeing we will be doing it by simply using yaml files.

![Example, this how we define Seller.](scripts/codgen/metdata/sales/yaml/seller.yml)


We can visualize it using PlanUML or Graphviz. 


 ![seller](../shared_data_product/docs/domain/sales/diagrams/seller.svg)

 3. Now we'll use Python script to translate above graph to AST that can be parsed by SQLGlot. It take one arguemnt path to a csv file where we define these variables: 

- `model_name`: Identifier for the model (e.g., `seller`, `product`).
- `yaml_path`: Path to the model's YAML configuration (e.g., `sales/yaml/seller.yml`).
- `integrated_model_directory`: Directory for storing model files (e.g., `models/sales/`).
- `domain`: Model's domain category, which usually translates to ACORD business capability (e.g., `sales`).

| model_name | yaml_path              | integrated_model_directory | domain |
|------------|------------------------|----------------------------|--------|
| seller     | sales/yaml/seller.yml  | models/sales/              | sales  |
| product    | sales/yaml/product.yml | models/sales/              | sales  |


4. Now we can run `scripts/codegen/integrated/main.py` in order to generate `seller.py` and `product.py` in sales directory/schema. 

`python scripts/codegen/integrated/main.py scripts/codegen/metadata/sales/integrated_tables.csv`


## Activity Schema
An Activity Schema data model is a new paradigm designed for modern data warehouses. It was created and implemented by Ahmed Elsamadisi at Narrator.

At its core an activity schema approach consists of transforming raw tables into a time series table called an Activity Stream. All downstream plots, tables, materialized views, etc used for BI are built directly from that table, with no other dependencies.

....to be continued


## Mart

### The Case for Implementing Metric Trees
Metric trees provide a structured, visual framework that clarifies how different metrics influence each other, facilitating better analysis and strategy.

### **What Are Metric Trees?**
Metric trees are logical representations of a business's growth model, showing the relationships between:

- **Output Metrics:** Key performance indicators (e.g., New Business Deals).
- **Input Metrics:** Factors that influence these outputs (e.g., Accepted Opportunities).
- **Relationships:** How these metrics are mathematically, causally, or correlationally connected.

### Benefits of Metric Trees:

1. **Enhanced Clarity:** Provides a clear view of all metrics and their interconnections, aiding in understanding performance drivers.
2. **Informed Decisions:** Supports robust growth models for experimentation and scenario simulation, enabling confident, data-driven decisions.
3. **Efficient Problem-Solving:** Identifies root causes of issues quickly by tracing influences through the metric tree.

### Building a Metric Tree:

1. **Define Key Metrics:** Start with a central 'North Star' metric (e.g., Revenue).
2. **Break Down Inputs:** Decompose this metric into contributing factors, creating a detailed view of performance drivers.
3. **Map Relationships:** Establish and analyze connections among metrics, uncovering dependencies and correlations.
