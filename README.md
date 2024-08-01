
# Introduction

Bi Factory is a internally developed tool for data analytics that gives data consumers a lot of flexibility as well as responsiblity for data quality, security, privacy, integrity, regulatory compliance, and governace. This leads to reduntant tasks and varied soluitons.

**- Problem:** There is the need to balance the autonomy provided by BI Factory with reducing repetitive tasks and regarding control over data managment.

**- Solution:** Solution presented in this repo is to implement a modern dataplatform in a monorepo to facilitate code reuse, collaboration and knowledge sharing, combined with automation.

## Core ideas
We have gathered a few new as well as old ideas to guide us during the implementation process. The goal is to create a platform that balances autonmy and decentralization with collaboration and shared best practices.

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

SQLMesh introduces concept of virtual environments which are isolated namespasces that allow you to test and preview your changes, without disturbing anyone.

### Prerequisite

#### software/libraries needed

* python 3.10

Below instruction are for ubuntu 22 (azure vm way of development)

```sh
sudo apt-get install libpq-dev
python3 -m pip install --user pipx
python3 -m pipx ensurepath
sudo apt install python3-venv
pipx install poetry==1.8.3
poetry config virtualenvs.in-project true
```

In case `python` command does not work then create a symlink: `ln -s $(which python3) /usr/bin/python`


#### setup

1. clone this repository
2. sqlmesh project is in folder: `sdp_sqlmesh`
3. create file `config/secret.env` it is needed with below variables in order to connect to trino and postgres state database. secrets are in vault.
    - [scoped_db_pass](https://vault-dev-oke-khors.k8s.tryg.net/ui/vault/secrets/ws-sdp-nordic-group/show/bf-database.sdp)
    - [state_db_pass](https://vault-dev-oke-khors.k8s.tryg.net/ui/vault/secrets/ws-sdp-nordic-group/show/state-database)

```sh
scoped_db_pass=
state_db_pass=
```

4. install needed libraries: `make install`

Note: In case to start from clean slate to get rid of venv, sqlmesh cache, logs etc. run: `make clean` Also, sometimes plan does not show backfill applied so need to do clean.

### Workflow

We'd like to follow trunk based development model, which means single branch, small incremental changes and frequent merges.

We use prod for development as well via virtual data environment. Check [here](https://tobikodata.com/virtual-data-environments.html) for more details.

#### changing/adding new models

1. create a feature branch from master: `git checkout -b feature-branch-name`

2. make changes/add models (with functional test/audits if any) as per requirement, check if existing models can be reused.

    for changes in rhs/ehs/integrated refer further below in readme.

    to run functional tests: `make test`

3. deploy to virtual data environment: `make plan-vdenv`

    this is intractive command to show what will be applied and can make virtual data environment (name: feature-branch-name) based on the changes done.

4. push feature branch to gitlab and create merge request.

    on merge request, deploy pipeline will run and do functional test, deploy to virtual data environment(name: feature-branch-name), diff with prod.

5. code review by peer.

6. merge to master once approved in review.

7. in gitlab pipeleline, review what all will be deployed and click `apply_to_prod` to deploy to prod.

    applying the plan to prod will normally be a virtual update, poiniting virtual layer(views) to the correct version of physical table.

    by applying the plan through the merge request we strive towards secure collaboration, risk reduction but maximal autonomy. This was a subject of architectural decision record[ for details see ADR0001](https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects/shared-data-product/-/blob/master/shared_data_product/docs/adrs/0002-centralized-plan-execution-in-sqlmesh.md?ref_type=heads)

#### add new data (kadl topics)

to be filled, also maybe point to Tryg360 docs for steps?

#### add raw data

Below steps are required to consume raw data, if it already does not exists in our space.

1. check raw data exists [here](https://cap-mirror-self-service.cap.tryg.net/)
2. raise gitlab mirroring request, [sample](https://gitlab.devops.prdroot.net/service/dwh/edh/tryg360-universe/self-service-platform/workplace/-/issues/742)
3. raise data access request, [instructions](https://docs.tryg360.net/platform/2.guides/2.how_to/2.request_data_access/index.html). merge request [sample](https://gitlab.devops.prdroot.net/service/dwh/edh/tryg360-universe/self-service-platform/workplace/-/merge_requests/513)
4. edit `sdp/Config.yaml`
5. redeploy bi factory

##### kafka ui

In case need to check raw topics or schema, can see that using kafka ui.

Prerequisite is to create file `kafkaui/secret.env` it is needed with below variables. secrets are in vault.

- [sasl_password_dev](https://vault-dev-oke-khors.k8s.tryg.net/ui/vault/secrets/ws-sdp-nordic-group/show/subscription-strimzi)
- [sasl_password_prod](https://vault-prod-oke-thor.k8s.tryg.net/ui/vault/secrets/ws-sdp-nordic-group/show/subscription-strimzi)
- [truststore_pass](https://docs.tryg360.net/beta/Workplace/Howto/connect_to_kafka.html?highlight=connect%20kafka#truststore)

```sh
sasl_password_dev=
sasl_password_prod=
truststore_pass=
```

Secondly, generate `truststore.jks` as mentioned in [docs](https://docs.tryg360.net/beta/Workplace/Howto/connect_to_kafka.html?highlight=connect%20kafka#truststore), and place it in folder `kafkaui`

To spin up UI: `make kafkaui` then browse [localhost:8080](http://localhost:8080/)

Note: `docker` & `docker compose` is required to run kafka ui


### Documentation

docs can be accessed locally based on the models in repo.

1. `make docs`
2. browse [localhost:8000](http://localhost:8000/)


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

Example tables in agreement domain:
```
|tab_name                      |predicate                      |dedup |column                                         | unique_key                    | domain    |
|------------------------------|-------------------------------|------|-----------------------------------------------|-------------------------------|-----------|
|insuranceagreement            |" typename not in ('MASTER') " |Y     |"[id,kafka_partition]"                         |                               | agreement |
|coverage                      |                               |Y     |"[id,kafka_partition]"                         |                               | agreement |
|coveragespecification         |                               |Y     |"[id,kafka_partition]"                         |                               | agreement |
|insuranceagreementstatus      |                               |Y     |"[id,kafka_partition]"                         |                               | agreement |
|jt_insuranceagreement_premium |                               |Y     |"[premium,insuranceagreement,kafka_partition]" | "premium,insuranceagreement"  | agreement |

```
3. To generate models, execute command with data DOMAIN: `make generate-rhs DOMAIN=agreement`

The script will create a model e.g., `stg_insuranceagreement.sql` a deduplicated version of `insuranceagreement`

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

To generate models, execute command with data DOMAIN: `make generate-enr DOMAIN=agreement`

## Create Integrated Layer
Complexity of automation increaseses slightly in this layer but we'd stil like to fall back on metadata here. Potentially, organically developing towards Enterprise Metadata Model.

In the first step we will simply create mapping from ACORD data model to business domains concepts eg., Customer, Seller, Product or Product Agreement.
Based on the input metadata, currently yaml, we will generate SQLMesh models.

Follow these steps to define mappings metadata.

1. First we will create metadata layer, by executing below. It will use connection details from `config.yaml` and gather information from `iceberg.information_schema.columns` on all the EHS views/tables.

`make create-metadata-layer`

2. Next we need to define the mapping for our business concept. It will be a graph that will translate into AST using SQLGlot library in SQLMesh. For time being we will be doing it by simply using yaml files.

[Example, this is how its defined in seller.](sdp_sqlmesh/scripts/codegen/metadata/sales/yaml/seller.yml)

We can visualize it using PlanUML or Graphviz.

![seller](shared_data_product/docs/domain/sales/diagrams/seller.svg)

3. Now we'll use Python script to translate above graph to AST that can be parsed by SQLGlot. It take one arguemnt path to a csv file where we define these variables:

- `model_name`: Identifier for the model (e.g., `seller`, `product`).
- `yaml_path`: Path to the model's YAML configuration (e.g., `sales/yaml/seller.yml`).
- `integrated_model_directory`: Directory for storing model files (e.g., `models/sales/`).
- `domain`: Model's domain category, which usually translates to ACORD business capability (e.g., `sales`).

| model_name | yaml_path              | integrated_model_directory | domain |
|------------|------------------------|----------------------------|--------|
| seller     | sales/yaml/seller.yml  | models/sales/              | sales  |

4. run: `make generate-int DOMAIN=sales` in order to generate `seller.py` in sales directory/schema.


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
