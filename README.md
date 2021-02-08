# Template for BIComponents (BI-Factory instantiation)
Template repo for scaffolding repositories to be used with the BI Factory.

This template should be considered to have the status Beta/Test, and should not be used for production workloads.
Breaking changes might be introduced here for any component at a later stage.

## Per-project Prerequisites
* Kubernetes namespace which is BI-Factory enabled.
* Kafka Service account with access to the topics you want to sink.
* Application registration principal (you should get this when requesting K8s namespace)

These can be provisioned [here](https://tryg01.atlassian.net/wiki/spaces/CD/pages/1546978131/Support).

You will also need to be able to operate these tools in a basic capacity:
* Git
* Gitlab pipelines
* Some database client (DBeaver, MSSMS)
* DBT for transformations 

Optionally for advanced users:
* kubectl 

## Step by step setup guide
### Forking the template repo:
Starting from [this path](https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects): 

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
First go to Settings->CI/CD, then add the following variables:  
From email:  
* CLIENT_ID (Application ServicePrincipal Username)
* CLIENT_SECRET (Application ServicePrincipal Password)
* KEYVAULT_NAME (Application Keyvault Name)
* namespace
* BOOTSTRAP_SERVERS
* KAFKA_USER (service account name)
* KAFKA_PASSWORD (service account token)

From portal (portal.azure.com):  
* KV_SUBSCRIPTION_ID
* KV_TENANT_ID (Directory ID)
* RESOURCE_GROUP (one of: dev-rg, test-rg, prod-rg)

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
git commit -m "initial commit"
git push 
```

Alternatively you can use a graphical git client like PyCharm. 

Gitlab will spin up a pipeline to deploy your BIComponent (database). 
Deploying a database should in general take less than 5 minutes after the pipeline is finished, however the first time in a namespace it might take up to 45 min (worst case).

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