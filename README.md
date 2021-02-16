# Template for BIComponents (BI-Factory instantiation)
Template repo for scaffolding repositories to be used with the BI Factory.

This template should be considered to have the status Beta/Test, and should not be used for production workloads.
Breaking changes might be introduced here for any component at a later stage.

When interacting with databases, please keep in mind that all databases are ephemeral, also in production.

## Table of contents:
0. Terms and abbreviations
1. Per-project Prerequisites
2. Step by step setup guide  
2.1  Forking the template repo  
2.2  Setting up deployment environments  
2.3  Adding pipeline variables  
2.4  Configure the BIComponent spec  
2.5  Commit and push your changes  
2.6  Accessing the database - Service User  
2.7  Accessing the database - Active Directory  
2.8  Setting up a local development environment  
2.9  Schedule DBT scripts  
3.  Potential error sources
4. Tips and tricks for advanced users
5. Folder structure - example setup

## Terms and abbreviations
| Term        | Explanation           
| ------------- |:-------------:|
| [Kubernetes](https://kubernetes.io/) / K8s      | Container orchestration platform. You can think of this as the non-database "servers". |
| [Kafka](https://kafka.apache.org/)              | Streaming platform. Data is stored here as "topics" - essentially persisted message queues. Authentication towards this data is done through service accounts.      | 
| [Git](https://try.github.io/)                   | Version control system. This keeps track of your configurations and code. We also use git to trigger Gitlab pipelines to execute the configuration.      |
| BIComponent / bc                                | BI-factory instantiation. You can think of a BIComponent as one database with it's auxiliary processes. The BIComponents "run" on Kubernetes. |
| Pipeline                                        | A set of steps executed in containers. In this context, the pipelines are generally used to deploy your configuration and code.  |
| Spec                                            | Short form for Specification.  |
| Kubectl                                         | Kubernetes command line client.  |
| CLI                                             | Command Line Interface |
| Service Principal                               | Programmatic "user identity". Usually used to authenticate/authorize program (machine) users.  |
| Entrypoint                                      | A command to start a program. In the context of DBT, the entrypoint will usually look something like "dbt run --params"  |
| Mutation / Immutable                            | Mutation simply means update. An immutable field is a field which can't be changed/updated. In the cases where you need to change these fields, delete the object and create it again. |
| Ephemeral                                       | Not permanently persisted. Ephemeral resources should, as a rule, be re-creatable from source (git). |
| [Cron](https://crontab.guru/)                   | Format used to schedule time.   |
| $                                               | Linux/Shell syntax to indicate a variable. Anywhere you see $ in this guide, you will need to replace that part with your own variable.  |
| #                                               | Indicates a comment. When included in scripts, the text after # will not run. |



## Per-project Prerequisites
* Kubernetes namespace which is BI-Factory enabled.
* Kafka Service account with access to the topics you want to sink.
* Application registration principal (you should get this when requesting K8s namespace)

These can be provisioned [here](https://tryg01.atlassian.net/wiki/spaces/CD/pages/1546978131/Support).

Note: The kubernetes namespace needs to be created with this variable "bi_factory_role = true" for your pipelines to work, please mention this in the kubernetes namespace
request.  

You will also need to be able to operate these tools in a basic capacity:
* [Git](https://try.github.io/)*  
* Gitlab pipelines
* Some database client (DBeaver, MSSMS)
* [DBT](https://docs.getdbt.com/) for transformations 
* [Yaml files](https://blog.stackpath.com/yaml/) for configuration
* Basic command line functions (like setting environment variables)
* Any text editor (not Word) - Good options are [PyCharm](https://www.jetbrains.com/pycharm/download/#section=windows) or [VSCode](https://code.visualstudio.com/), these come with Git.

*Git is a large topic, and you don't need to know everything. A basic understanding of repositories and commits will probably be enough for this guide.

Optionally for advanced users:
* kubectl (requires linux VM in Azure CAP)

## Step by step setup guide
### Forking the template repo
Starting from [this path](https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects) (you can also
see other bi-factory projects here if you are in doubt): 

* Create a new project by clicking "New project"
* Click "Create from template", then "Group"
* Select BIComponent-template
* For project URL, make sure you have selected "service/dwh/edh/factories/bi-factory-projects"
* Give your project a unique name and create.

### Setting up deployment environments
* Operations / environment / New Environment
* Name it "dev" and create
* Repeat for "test" and "prod"

### Adding pipeline variables
From requesting the kubernetes namespace and kafka service accounts, you should have received 3 emails (2 which are required) with credentials.
To add these to the pipeline, first go to Settings->CI/CD, then add the following variables:  
Service principal mail:
* CLIENT_ID (Application ServicePrincipal Username)
* CLIENT_SECRET (Application ServicePrincipal Password)
* KEYVAULT_NAME (Application Keyvault Name)
* KV_TENANT_ID (see "--tenant" from email)

Kafka mail (these can be automatically inferred in the future):
* BOOTSTRAP_SERVERS
* KAFKA_USER (service account name)
* KAFKA_PASSWORD (service account token)

Repeat for test + prod, some of these variables can be shared for all environments, like namespace.
For the environment specific variables (changes between dev, test, and prod), please specify the environment in the GUI.
If you are in doubt, specify the environment.

### Configure the BIComponent spec
WARNING: If you change any of the fields in the BIComponent which are marked as immutable (metadata.name + project.name), you will end up in an inconsistent state.
This will only affect your project, but will need a manual fix, so please don't mutate these fields (validation is TBI).

First rename the sample_project folder to an appropriate value, for example the project name.  
Important: The folder name needs to be lowercase / underscores.

Next, fill the fields in the Config.yaml file, as specified in the inline comments.
Anything below the database section is optional and can be omitted if you are just getting started. Example bare-bones config:

```yaml
apiVersion: bi-factory.tryg.com/v1alpha1
kind: BIComponent
metadata:
  name: sample_project  
spec:
  project:
    name: sample_project 

  kafka:  
    topics:
      avro:
        - RAW.my-topic-1
```

### Commit and push your changes
This step will "activate" your changes:
```shell script
git add .
git commit -m "initial commit"
git push 
```

Alternatively you can use a graphical git client like PyCharm. 

Gitlab will spin up a pipeline to deploy your BIComponent (database). 
Deploying a database should in general take less than 5 minutes after the pipeline is finished, however the first time in a namespace it might take up to 45 min (worst case).

### Accessing the database - Service User
This part is subject to improvement. Currently you will need to use kubectl to extract the generated secrets if you want to use the service user (replace $project.name with the project.name you put in the BIComponent file):

```shell script
# Commands to print each field
kubectl get secret bf-database.$project.name -o=json | jq .data.scoped_db_user | base64 -d -i
kubectl get secret bf-database.$project.name -o=json | jq .data.scoped_db_pass | base64 -d -i
kubectl get secret bf-database.$project.name -o=json | jq .data.db_name | base64 -d -i
kubectl get secret bf-database.$project.name -o=json | jq .data.db_server | base64 -d -i

# Command to print ALL fields
kubectl get secret bf-database.$project.name -o go-template='{{range $k,$v := .data}}{{printf "%s: " $k}}{{if not $v}}{{$v}}{{else}}{{$v | base64decode}}{{end}}{{"\n"}}{{end}}'
```

Running these commands will give you 1: username, 2: password, 3: database name, 4: database server url, for the database scoped admin service-user.
Currently these secrets don't have a timeout, so you should only need to do this when you create the namespace, or if you manually rotate the secrets.
All your scheduled jobs will run with these credentials.

### Accessing the database - Active Directory
An alternative method of accessing the database is to use a bootstrap script to give yourself AD access. If you choose this route, you can use this script (change the email to yourself), and schedule it 
to run at database startup:

```python
from py_db_query import run_query

query = f"""
    GRANT CONTROL TO "me.myself@tryg.no";
"""

run_query(query)
```

Scheduled in the BIComponent like this ($APP/scripts/auth_script.py containing the above code):
```yaml
scripts:
- name: my-initial-authorization
  entrypoint: python -m auth_script
  schedule:
    priority: 1  
```

Using this method you will need to infer the database name manually. The databases are currently named 
like this (subject to change): 

```go
  dbName := strings.ReplaceAll(b.Namespace+"_"+b.Spec.Project.Name, "-", "_")
```
This will evaluate to {$NAMESPACE}_{b.Spec.Project.Name} where b is your BIComponent, and all "-"s are replaced with underscores.
For example my_namespace_my_project. This naming is to avoid collisions across multiple projects. The database server urls 
should be available in the main BI-Factory repo README.

### Setting up a local development environment
At this point, you should be able to access the database. As pipelines are long running, it's recommended to do development locally
before deploying it with the pipeline. For running dbt locally against a database, you will need the following tools:
* Python 3.6+ (Anaconda is fine) with pip
* Git
* ODBC drivers - [download](https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server?view=sql-server-ver15)
* DBT

It is recommended to use a virtual python environment. If you are using PyCharm you can do this in File/Settings/Project/Python interpreter. 
For CLIs, it will depend a bit on which type of environment you are using, this should not be difficult to google.

After activating your virtual environment, you can install DBT with one of these commands:

```shell script
  pip install dbt  # VM
  pip install --proxy tcsproxy:8080 --trusted-host pypi.org --trusted-host pypi.python.org --trusted-host files.pythonhosted.org --default-timeout=1000 dbt  # local machine
```

To access DBT, you will need a profiles.yml file with your credentials. This will be different depending on if you are using 
the service principal credentials or AD. These credentials will be injected with the following environment variables 
automatically when scheduled on kubernetes.

For service principals: 
```yaml
azuresql:
  target: default
  outputs:
    default:
      type: sqlserver
      driver: 'ODBC Driver 17 for SQL Server' 
      server: "{{env_var('db_server')}}"
      port: 1433
      user: "{{ env_var('scoped_db_user') }}"
      password: "{{ env_var('scoped_db_pass') }}"
      database: "{{ env_var('db_name') }}"
      schema: dbo

    local:
      type: sqlserver
      driver: 'ODBC Driver 17 for SQL Server'
      server: "{{env_var('db_server')}}"
      port: 1433
      windows_login: True
      database: "{{ env_var('db_name') }}"
      schema: dbo
```

Keep in mind you will need to reference the default schema in your entrypoint for BIComponents, for example:
```yaml
  database:
    type: azure_sql
    scripts:
      - name: my-transform  
        entrypoint: dbt run --profiles-dir profile --target default 
        schedule:
          cron: "*/30 * * * *" # every 30th minute

```

When running dbt locally, you will need to first export the environment variables (Windows example):

```bat
SET db_server=dev-sqlserver-avocado.database.windows.net  # dev
SET db_name=my_db_name_here
SET scoped_db_user=my_user_name_here  # if using database user
SET scoped_db_pass=my_db_password_here  # if using database user

dbt run --profiles-dir profile --target local  # if using AD
dbt run --profiles-dir profile --target default  # if using database user
```



### Schedule DBT scripts
As shown above, you can include scripts in your BIComponent to schedule arbitrary code:
```yaml
database:
  type: azure_sql
  scripts:
    - name: my-transform  
      entrypoint: dbt run --profiles-dir profile --target default 
      schedule:
        cron: "*/30 * * * *" # every 30th minute
    - name: my-startup-script
        entrypoint: echo "placeholder"
        schedule:
          priority: 1  
```

You can include as many scripts as you want. These are scheduled according to the following mechanisms:
* Scripts with schedule.priority are scheduled before scripts with schedule.cron.
* Scripts with schedule.priority are run sequentially based on descending priority (higher number = higher priority)
* If any script with schedule.priority fails, no more scripts will run until this is fixed.
* After all scripts with schedule.priority has run, all cron scripts will be scheduled asynchronously (at once).
* All scripts with schedule.cron run independently.

If you have a lot of scheduled jobs, please keep in mind your namespace pod limit. This number is specified in your jira 
request for namespace. By default, you will have 1-3 (constants subject to change) pods running in your namespace to ingest data
into the database. Each script you schedule will have a pod count of 1 while it is running. So if you have a namespace limit of 10 pods,
this should scale comfortably up to 6+ scripts.

## Potential error sources
Please be aware at the current iteration that any user errors will silently fail, and still produce green pipelines.
Examples of what could be wrong:
* Any of the Kafka topics you requested does not exist, or has a typo. This will most likely lead to no topics being consumed.
* Mutation of immutable fields in the BIComponent spec will lead to orphaned objects, please don't do this.
* Any of the code you have written can potentially fail, as these run asynchronously with respect to pipelines, you will not receive any feedback on this without
checking the job status (automated alerting TBI). Making sure your DBT code runs locally before deployment can mitigate this somewhat. Logs from any of your jobs can be found in Kibana,
or by inspecting the pod with kubectl.
* Failures can also occur due to environment variable naming or values. 

If any pipeline fails explicitly (red pipeline), this is likely due to variables in the pipeline, or similar issues.
If this happens, please check that you followed the above points, and that all your variables exists and are correct. Pipelines
can also exhibit a range of transient/external issues, so you might need to get support if all the above was correct.

## Tips and tricks for advanced users
If you are willing to use kubectl (and have a Linux workstation), you can get substantial insight into how your BIComponents are doing. 
This command will give you the current spec and status of your BIComponent.
```shell script
kubectl get bc -o=yaml 
kubectl get BIComponents -o=yaml # equivalent command
```
Producing output like this:
```yaml
...
spec:
    kafka:
      topics:
...
status:
    consumer_suffix: "301094966"
    database: hasData
    job_status:
      my-startup-script: complete
      my-transform: hasRun
    tables:
    - MESSAGE
    - METADATA
    - t1
    - t2
    - t3
```
Detailed documentation on how the BIComponents are processed is provided in the main BI-factory repo, so we will just note
a couple of details here:
* status.database can currently take any of the values (down, up, hasTables, hasData). Each of these states include the preceding, for example hasTables also implies the database is up. If the database is in the hasData state, then we are in the desired state. 
    * Any BIComponent will transition through all of these states when created, and barring any errors they will converge to the final state. This can potentially take some minutes.
* status.job_status describes how our scheduled scripts are progressing. The states for a non-cron script is currently (pending, scheduled, complete) and for cron-jobs (pending, scheduled, hasRun).
If any job fails, they will be stuck in scheduled state (in the future this state should change to say failed).
* status.tables includes a list of all the tables in the dbo schema.

You can also use the regular kubectl commands to inspect the objects in your namespace:
```shell script
    # general commands
    kubectl get pods
    kubectl get jobs
    kubectl get cronjobs
    kubectl get secrets
  
    # useful debugging tools
    kubectl logs $pod-name-here
    kubectl describe pod/job 

    # real time updates on the command line, also works with standard objects
    kubectl get bc --watch
    kubectl get bc $my-bc-metadata-name -o=yaml --watch  
```

# Folder structure - example setup
Any repository supports an arbitrary number of databases. Each database has some configuration (and optionally transformation files).
The scope of all the things related to a database is included in the BIComponent concept. The following figure shows an example 
with 2 BIComponents. The BIComponents can share Kafka (or EDH) credentials, but the access of the database will be isolated (two sets of credentials will be generated).

![folder structure](framework/figures/folder_structure.png "folder_structure")

In order to avoid naming collisions within the namespace, the following naming convention is recommended (for sample_project_2 in the figure):
```shell script
apiVersion: bi-factory.tryg.com/v1alpha1
kind: BIComponent
metadata:
  name: sample_project_2  
spec:
  project:
    name: sample_project_2 
```

The rest of the Config.yaml files can be identical (although you probably want to change something for functional reasons since you have 2).

The files outside of the red boxes above can be disregarded completely. They are there to generate pipelines when you deploy with git.