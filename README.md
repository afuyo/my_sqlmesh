# Template for BIComponents (BI-Factory instantiation)
Template repo for scaffolding repositories to be used with the BI Factory.

This template should be considered to have the status Beta/Test, and should not be used for production workloads.
Breaking changes might be introduced here for any component at a later stage.

## Per-project Prerequisites
* Kubernetes namespace which is BI-Factory enabled.
* Kafka Service account with access to the topics you want to sink.
* Application registration principal (you should get this when requesting K8s namespace)

These can be provisioned [here](https://tryg01.atlassian.net/wiki/spaces/CD/pages/1546978131/Support).

Note: The kubernetes namespace needs to be created with this variable "bi_factory_role = true" for your pipelines to work, please mention this in the kubernetes namespace
request.


You will also need to be able to operate these tools in a basic capacity:
* Git
* Gitlab pipelines
* Some database client (DBeaver, MSSMS)
* DBT for transformations 

Optionally for advanced users:
* kubectl 

## Step by step setup guide
### Forking the template repo:
Starting from [this path](https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects) (you can also
see other bi-factory projects here if you are in doubt): 

* Create a new project by clicking "New project"
* Click "Create from template", then "Group"
* Select BIComponent-template
* For project URL, make sure you have selected "service/dwh/edh/factories/bi-factory-projects"
* Give your project a unique name and create.

### Setting up deployment environments:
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

Kafka mail:
* BOOTSTRAP_SERVERS
* KAFKA_USER (service account name)
* KAFKA_PASSWORD (service account token)

Repeat for test + prod, some of these variables can be shared for all environments, like namespace.

### Configure the BIComponent spec
WARNING: If you change any of the fields in the BIComponent which are marked as immutable (metadata.name + project.name), you will end up in an inconsistent state.
This will only affect your project, but will need a manual fix, so please don't mutate these fields (validation is TBI).

First rename the sample_project folder to an appropriate value, for example the project name. The naming needs to be lowercase / underscores.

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
This part is subject to improvement. Currently you will need to use kubectl to extract the generated secrets if you want to use the service user:

```shell script
kubectl -n $NAMESPACE get secret bf-database -o=json | jq .data.scoped_db_user | base64 -d -i
kubectl -n $NAMESPACE get secret bf-database -o=json | jq .data.scoped_db_pass | base64 -d -i
kubectl -n $NAMESPACE get secret bf-database -o=json | jq .data.db_name | base64 -d -i
kubectl -n $NAMESPACE get secret bf-database -o=json | jq .data.db_server | base64 -d -i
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

Scheduled in the BIComponent like this (auth_script.py containing the above code):
```yaml
scripts:
- name: my-initial-authorization
  entrypoint: python -m auth_script.py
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


### Schedule DBT scripts
See the database.scripts section of the BIComponent spec for examples on how to schedule scripts. The entrypoints will be relative
to $YOURPROJECTFOLDER/scripts/ .

### Potential error sources
Please be aware at the current iteration that any user errors will silently fail, and still produce green pipelines.
Examples of what could be wrong:
* Any of the Kafka topics you requested does not exist, or has a typo. This will most likely lead to no topics being consumed.
* Mutation of immutable fields in the BIComponent spec will lead to orphaned objects, please don't do this.
* Any of the code you have written can potentially fail, as these run asynchronously with respect to pipelines, you will not receive any feedback on this without
checking the job status (automated alerting TBI). Making sure your DBT code runs locally before deployment can mitigate this somewhat. Logs from any of your jobs can be found in Kibana.

If any pipeline fails explicitly (red pipeline), this is likely due to variables in the pipeline, or similar issues.
If this happens, please check that you followed the above points, and that all your variables exists and are correct. Pipelines
can also exhibit a range of transient/external issues, so you might need to get support if all the above was correct.