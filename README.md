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

After the changes has gone through peer review from the members of your team/domain, the gitlab runne will perform the MR. It will execute `format` command to ensure code standards and `plan` to apply the virutal update. 

`sqlmesh format`
`sqlmesh plan`

## Create RHS layer
RHS, Raw Historize Layer, stores all the raw data and history of changes as it looks in the source eg. Tryg360. We are currently only take care of deduplication and no type2 history 

Generation of this layer is fully automated and metadata driven. 

1. Create metadata. If not alerady present you will need to add the ACORD entity/table into the right csv file. For example agreement domain is located in `scripts/codegen/metadata/agreeement/rhs_tables.csv`

It contains table name as defined in dbo(raw data) schema, predicate that defaults to `1=1` if left empty, column of list of columns used for partioning(group by) and unique key/primary key which defaults to id and lastly the name of the domain it belongs to. 

```csv
tab_name,predicate,dedup,column,unique_key,domain
insuranceagreement," typename not in ('MASTER') ",Y,"[id,kafka_partition]",,agreement
coverage,,Y,"[id,kafka_partition]",,agreement
coveragespecification,,Y,"[id,kafka_partition]",,agreement
insuranceagreementstatus,,Y,"[id,kafka_partition]",,agreement
jt_insuranceagreement_premium,,Y,"[premium,insuranceagreement,kafka_partition]","premium,insuranceagreement",agreement

```
