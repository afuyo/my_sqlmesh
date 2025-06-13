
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

In the project we using:

- **python**: 3.10
- **make**: its `Makefile` in repo root, used as a wrapper, for executing commands like sqlmesh & metadata driven generation of models for rhs, enr, int layer, this helps in:
    - guiding the process
    - short make command instead of repeating full command
    - managing the environment and related variables
    - managing the secret
    - using same make targets in deployment pipeline
- **poetry**: for python package manager.


### Setup

Here we using azure vm for development. In case need to provision VM. Please follow [self service](https://gitlab.devops.prdroot.net/service/dwh/devops/devops-self-services/azure-vm-self-service). To add Ubuntu 22 VM, need to put details in [file](https://gitlab.devops.prdroot.net/service/dwh/devops/devops-self-services/azure-vm-self-service/-/blob/main/workstation_definitions/linux_workstations_ubuntu_2204.tf?ref_type=heads)

Recommended VM setting:
- vm_size: `Standard_D4as_v5`, as its with 4 core.
- ssh_public_key_data: `generate and put ssh public key`, so that it does not ask for password everytime when making connection to vm


To generate ssh key pair: If using vs code on local windows then use powershell. replace `your_email`, and use default location with empty passphrase. [reference](https://docs.gitlab.com/ee/user/ssh.html#generate-an-ssh-key-pair)

Use the content of file `~/.ssh/id_ed25519.pub` to put in `ssh_public_key_data`

```powershell
ssh-keygen -t ed25519 -C "your_email"
cat ~/.ssh/id_ed25519.pub
```

#### How to connect to VM

- Make sure VM is started from the azure portal
- Press Ctr + Shift + X, to get to extensions, search `Remote Development` and install, this will be used to make connection from local vs code to vm via ssh
- Press Ctrl + Shift + P, to get to command palette and select `Remote-SSH: Add New SSH Host` and put details as required `ssh user_name@ip`, this will add the remote vm connection
- Press Ctrl + Shift + P, to get to command palette and select `Remote-SSH: Connect to Host` and select previously added host, it will make connection to the remote vm
- Open terminal and use it for further needed libraries and setup, then all the developemnt work will be on the remote VM which has proper connection open for state database and k8s


Below are the instruction for needed libraries, should be executed on the remote vm, if not connected to vm please [follow](#how-to-connect-to-vm). These must be executed if have reprovisioned the VM (like doing any changes in VM repository).


```sh
sudo apt-get install libpq-dev -y
python3 -m pip install --user pipx
python3 -m pipx ensurepath
source ~/.bashrc
sudo apt install python3-venv -y
pipx install poetry==1.8.3
poetry config virtualenvs.in-project true
sudo ln -s $(which python3) /usr/bin/python
```


#### repo setup

1. setup git config by replacing `your_name` and `your_email`

```sh
git config --global user.name "your_name"
git config --global user.email "your_email"
```

2. clone this repository, run `cd shared-data-product` and all further commands/paths are based on this working directory(repo root).
3. create file `config/secret_ENV.env` it is needed with below variables in order to connect to trino and postgres state database. secrets are in vault. ENV should be dev/prod and find secrets from respective vault.
    - scoped_db_pass
    - state_db_pass

```sh
scoped_db_pass=
state_db_pass=
```

4. install needed libraries: `make install`

### Workflow

We'd like to follow trunk based development model, which means single branch, small incremental changes and frequent merges.

We use prod for development as well via virtual data environment. Check [here](https://tobikodata.com/virtual-data-environments.html) for more details.

![workflow](shared_data_product/docs/img/dev_process/workflow.png)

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


### run sqlmesh on dev infra (from local/VM terminal)

It is an isolated setup which can be deployed via gitlab using feature branch with prefix `dev`, mainlt to test out infra related changes. Not to be used for normal data products developement.

need to set `ENV` while running the commands, then all `make` commands will work on dev infra.
example: `make plan-vdenv ENV=dev`

for automated deployment:

1. make feature branch with prefix `dev`
2. push the changes to gitlab and it will deploy to main env(prod) of dev


### catalog management

we use below catalogs:

1. green/blue: kadl subscription data, used as green/blue deployment, one of it will be connected to prod sqlmesh, and other used to test in feature branch before switching
2. raw: raw topics data
3. sdp: default, where all sqlmesh models will write to

for changing kadl catalog:

need to follow below steps, which will point to the new catalog `green` / `blue` since all the kadl data (`dbo` tables) are used in rhs only.

1. use feature branch
2. change catalog name `catalog_kadl` in respective `config/ENV.env` file
3. generate rhs again by running: `make generate-rhs-all`
4. search for old catalog name if its still refrenced in the models (it can be the case if metadatadriven approach is not used and models are generated manually). it needs to be changed manually or add to the respective csv file and execute step 3 again.
5. commit and push changes, create MR


### sqlmesh upgrade / start from clean slate

In case need to start from clean slate to get rid of venv, sqlmesh cache, logs etc or in case of sqlmesh upgrade, need to follow below steps, it will install and setup the venv. Also, sometimes plan does not show backfill applied so need to do clean.

1. `make clean`
2. `make install`

### Documentation

docs can be accessed locally based on the models in repo.

1. `make docs`
2. browse [localhost:8000](http://localhost:8000/)

#### bypass make (use with caution)

Only use in cases other than mentioned above

1. execute `poetry shell` to get in poetry shell
2. export environment variables from `config/` as needed
3. execute sqlmesh commands directly, example: `sqlmesh -p sdp_sqlmesh/ test`
4. `exit` to come back to default shell


### kadl upgrade

#### compatibility check

Run below command to find differences comparing kadl version old and kadl version new. This command takes two input parameters :

1. `KADL_VERSION_OLD` : old version (normally that would be the current one we are using)
2. `KADL_VERSION_NEW` : new version (the new version we are comparing with)

In the example below, that would be t360_2509 and t360_2519. However, any version can be compared with a different one.

`make kadl-upgrade-compatibility-check KADL_VERSION_OLD=t360_2509 KADL_VERSION_NEW=t360_2519`

Main things it will highlight are:

1. different datatypes
2. is nullable
3. missing columns


## Create RHS layer
Due to our sources being kafka-topics, there is a decently high chance that they contain duplicates.\
This applies to sources coming from Tryg360\
These may stem from "the nature of streaming" itself, reprocessing/reloads being done upstream etc. \
Irrespective of the reason(s), we deduplicate the data in our sources, as our first processing step. This is done in what we refer to as the RHS-layer - Raw Historized.
Essentially, we do two things:\
1) we **deduplicate the data** - at the source-topics' level of granularity. Ie. we keep all columns/fields in the underlying source-topic. Any (technical) duplicates are removed.\
2) we **persist the data** from our source in a table. This is deliberate, to keep a persisted "copy" of the data, (somewhat) less subject tom upstream-processing and -glitches. Ie, less volatile.

(Please note that for sources that are coming from raw kafka-topics (i.e not Tryg360), this is done somewhat differently: the data is ismply persisted in the RHS-layer, the deduplication takes place in the EHS-layer)

As a consequence of these actions, the RHS-layer stores all the raw data and history of changes as it looks in the source eg. Tryg360. We are currently only taking care of the deduplication. Generation of this layer is fully automated and metadata driven - it is a pattern of logic applied to all sources. For more instructions on how to process a given source-topic and apply RHS-logic, see below:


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
- `batch_size` : Number of days data to process, default: 360

For example:
```csv
tab_name,predicate,dedup,column,unique_key,batch_size
insuranceagreement," typename not in ('MASTER') ",Y,"[id,kafka_partition]",,
coverage,,Y,"[id,kafka_partition]",,60
coveragespecification,,Y,"[id,kafka_partition]",,
insuranceagreementstatus,,Y,"[id,kafka_partition]",,
jt_insuranceagreement_premium,,Y,"[premium,insuranceagreement,kafka_partition]","premium,insuranceagreement",60
```

Example tables in agreement domain:
```
|tab_name                      |predicate                      |dedup |column                                         | unique_key                    | batch_size|
|------------------------------|-------------------------------|------|-----------------------------------------------|-------------------------------|-----------|
|insuranceagreement            |" typename not in ('MASTER') " |Y     |"[id,kafka_partition]"                         |                               |           |
|coverage                      |                               |Y     |"[id,kafka_partition]"                         |                               |60         |
|coveragespecification         |                               |Y     |"[id,kafka_partition]"                         |                               |           |
|insuranceagreementstatus      |                               |Y     |"[id,kafka_partition]"                         |                               |           |
|jt_insuranceagreement_premium |                               |Y     |"[premium,insuranceagreement,kafka_partition]" | "premium,insuranceagreement"  |60         |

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
Once we have a deduplicated set of data stored in a table, we apply an additional layer/step of processing, in what we refer to as the EHS-layer - Enriched historized.
All EHS-logic is applied using RHS-tables as sources.

 

1) **Historization/SCD2-timelines**: all of our sources contain SCD2-/type2-data. That is to say, that for a given key/id we have multiple records, each with their own timestamp/startdate. \
Each record and it's timestamp/startdate is representative of a change in attribution - in a sense, a change to the record/key. \
In order to be able to handle and process SCD2-/type2-timelines in a decently straightforward manner, we calculate an endddate for each record/key. \
This is essentially done by using an analytical lead-function which finds the "next" or subsequent startdate for a given record/key when the records associated with the key are ordered by the startdate/timestamp.\
This "next-startdate" is used as an endddate. In the case of a "current-state"-record, we define the enddate as "9999-12-31 23:59:59". This allows us to easily find and define current-states (ie type1), which is what likely will be needed and used in many/mopst downstream usages.


Thus, assume we have the following records for a given key/ID

 

RHS_Person

<figure>

<table>
<tr>
<td>ID</td>
<td>Name</td>
<td>Surname</td>
<td>valid_from</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Johnsen</td>
<td>20230212</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit</td>
<td>20250101</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit-Johnsen</td>
<td>20250401</td>
</tr>
</table>

</figure> 

 

By applying the aforementioned logic, by using the lead-function to calculcate a valid_to-date, we end up with this:\
 

<figure>

<table>
<tr>
<td>ID</td>
<td>Name</td>
<td>Surname</td>
<td>valid_from</td>
<td>valid_to</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Johnsen</td>
<td>20230212</td>
<td>20250101</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit</td>
<td>20250101</td>
<td>20250401</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit-Johnsen</td>
<td>20250401</td>
<td>9991231 </td>
</tr>
</table>

</figure>(the 9991231-value for valid-to on the last/most recent record signifies that is the current, valid, record)

 

2) **Enrichment/renaming**: many of sources contain the exact same columns/fields in multiple, different, topics. \
In order to ensure that all fields/columns have completely unique names, we rename all columns. That is essentially done by simply prefixing the column with the name of the table/topic\
Ie, asssume we have an RHS-table called RHS_PERSON, containing the columns ID, Name, Surname, valid_from and valid_to.\
The renamed version of these coliumns are thus Person_ID, Person_Name, Person_Surname, Person_valid_from and Person_valid_to\
(note that we use the original topic-name in our renaming, we skip the RHS-prefix)

 

\
Thus, after applying both SCD2-logic and renaming, we end up with this:

 

<figure>

<table>
<tr>
<td>PERSON_ID</td>
<td>PERSON_Name</td>
<td>PERSON_Surname</td>
<td>PERSON_valid_from</td>
<td>PERSON_valid_to</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Johnsen</td>
<td>20230212</td>
<td>20250101</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit</td>
<td>20250101</td>
<td>20250401</td>
</tr>
<tr>
<td>1</td>
<td>Kjetil</td>
<td>Mollatveit-Johnsen</td>
<td>20250401</td>
<td> </td>
</tr>
</table>

</figure> 

 

All EHS-logic is applied to RHS-tables and are for the most part stored as views - Tosca-data being the exception. For Tosca, EHS is persisted as tables
EHS is done in an automated way - it is a pattern of logic applied to all sources. For more instructions on how to process a given source-topic and apply RHS-logic, see below

In summary, where we'd like to handle business validity timeline and schema or schema evolution. This layer is virtual, creating views on top of RHS table and handles following concerns:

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
