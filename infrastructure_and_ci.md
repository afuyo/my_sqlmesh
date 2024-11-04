# Gitlab CI
## Overview

- Build. Always run on merge to master.
  - **build_and_push_sqlmesh_image**: Builds and pushes the SQLMesh Docker image.
  - **build_and_push_sdp_image**: Builds and pushes the SDP Docker image.
- Format Check: Runs a pre-commit check to ensure code adheres to style guidelines. SQLmesh only.
- Test: Executes functional tests. SQLmesh only.
- Deploy:
  - infrastructure:
    - **deploy_$[[ inputs.environment ]]_infrastructure**: Deploys the infrastructure folder.
    - **deploy_$[[ inputs.environment ]]_sqlmesh**: Deploys the SQLMesh cronjob.
  - sqlmesh:
    - **diff_with_prod**: Compares changes between the dev environment and production, applying differences where needed.
    - **apply_to_prod**: Applies changes to production after the comparison.
  - dbt:
    - **deploy_$[[ inputs.environment ]]_sdp_dbt**: Deploys dbt cronjob in sdp/cronjob/dbt-cron.yaml.

## Deleting Resources
To delete resources use kubernetes. On WebIDEs k9s is installed and gives kubernetes a minimal GUI.
First activate k9s by
```bash
k9s
```
Select the resource type you want to delete by writing `:<resource type>` and enter. Resource type can be `bc, sub, flink, minio, trino, cj, job` etc.

Fx to delete a cronjob first find the cronjob you want to delete by selecting the cronjob resource type and move the pointer to the cronjob. Then press `ctrl+d` and `y` to confirm.

# Medium Abstraction Layer Setup

## Introduction

The **Medium Abstraction Layer (MAL)** is a crucial component of our data processing architecture. It acts as an intermediary between raw data sources and our analytical tools, facilitating efficient data ingestion, storage, and querying. The MAL leverages **MinIO** for storage, **Flink** for data processing, and **Trino** for querying. This document provides a detailed overview of the MAL setup and explains how to use it effectively, including a method to combine multiple Trino configurations into a single instance.

## Components Overview

### MinIO

**MinIO** is an object storage server compatible with Amazon S3 cloud storage service. In our setup, MinIO serves as the storage layer between Flink and Trino.

- **Purpose**: Stores processed data in the Iceberg format, which is optimized for big data analytics.
- **Authentication**: Utilizes existing `bf-database.sdp` credentials sourced from Kafka secrets or Vault.

### Flink

**Apache Flink** is a framework and distributed processing engine for stateful computations over unbounded and bounded data streams.

- **Purpose**: Reads data from Kafka topics and writes it to MinIO in the Iceberg format.
- **Configuration**:
  - Each Flink job can read from multiple topics but writes to a single MinIO instance.
  - To prevent job failures due to overlapping topics, we:
    - Explicitly specify the topics each Flink job reads.
    - Use a linter tool to check for overlapping topics across different Flink jobs.

#### Linter Usage

To ensure there are no overlapping topics between different Flink jobs, run:

```bash
./golinter/flink --dir infrastructure
```

**Note**: If you have multiple Flink jobs writing to multiple MinIO instances, the linter may raise false positives. In such cases, check overlaps within a specific deployment using:

```bash
./golinter/flink --dir infrastructure/<week>
```

### Trino

**Trino** is a distributed SQL query engine designed to query large data sets.

- **Purpose**: Queries data stored in MinIO.
- **Configuration**:
  - Uses the same credentials as MinIO for seamless access.
  - Configured with catalogs that connect to specific MinIO instances.
  - **Trick**: Combines multiple catalogs into a single Trino instance to query data from multiple MinIO instances efficiently.

#### Trino Catalog Configuration

##### Standard Configuration Example

```yaml
- fromS3: 
    credentials:
      name: bf-database.sdp
    metaStoreURL: thrift://bc-hive-meta-<minio-name>:9083
    s3URL: http://bc-minio-<minio-name>:9000
  name: iceberg
```

This configuration creates a `ConfigMap` named `trino-catalog-<minio-name>` with the key `iceberg.properties`.

##### Combining Multiple Trino Configurations (The Trick)

Instead of deploying separate Trino instances for each MinIO, we can **combine multiple catalogs into a single Trino instance**. This approach simplifies management and allows querying across different MinIO instances seamlessly.

###### Combined Configuration Example

```yaml
apiVersion: bi-factory.tryg.com/v2
kind: Trino
metadata:
  name: sdp-mal
  namespace: ws-sdp-nordic-group
spec:
  authentication:
    credentials:
      name: bf-database.sdp
  catalogs:
    - fromConfig:
        name: trino-catalog-sdp-mal-raw
        key: iceberg.properties
      name: raw
    - fromConfig:
        name: trino-catalog-sdp-mal-w35
        key: iceberg.properties
      name: w35
    - fromConfig:
        name: trino-catalog-sdp-mal-w41
        key: iceberg.properties
      name: w41
    - fromConfig:
        name: oracle-cm
        key: oracle.properties
      name: oracle
  config:
    minMemory: 1Gi
  scaleDown:
    afterInactivitySeconds: 10
    enabled: true
```

In this configuration:

- **fromConfig**: References existing `ConfigMaps` that contain the `iceberg.properties` for each MinIO instance.
- **name**: Assigns a unique catalog name for each MinIO instance, allowing you to query them separately within Trino.
- **Advantage**: This method consolidates all catalogs into a single Trino deployment, reducing resource usage and simplifying maintenance.

###### How It Works

- **Catalogs**: Trino uses catalogs to connect to different data sources. Each catalog corresponds to a MinIO instance in our setup.
- **ConfigMaps**: The `fromConfig` section references pre-existing `ConfigMaps` that hold the necessary properties to connect to each MinIO's Hive Metastore and S3 endpoint.
- **Querying Data**: Within Trino, you can use the catalog names to query data from different MinIO instances:

  ```sql
  SELECT * FROM w35.schema.table_name;
  SELECT * FROM w41.schema.table_name;
  ```

## Data Flow Overview

Our data pipeline consists of the following flow:

1. **Flink** reads data from Kafka topics.
2. **Flink** writes data to **MinIO** in the Iceberg format.
3. **Trino** queries data from **MinIO**.

### Architecture Diagram

```mermaid
graph 
    subgraph Trino
        A[sdp]
    end
    
    A -->|raw| G

    subgraph MinIO
        E[W35]
        F[W41]
        G[raw]
    end
    
    A --> E
    A --> F

    subgraph Flink
        H[Agreement-w35]
        I[Party-w35]
        J[Agreement-w41]
        K[Party-w41]
        L[raw etc]
        M[raw fks]
        N[raw-tosca]
    end

    E --> H
    E --> I
    F --> J
    F --> K
    G --> L
    G --> M
    G --> N
```


In this diagram:

- Multiple Flink jobs write to their respective MinIO instances.
- A single Trino instance connects to all MinIO instances using multiple catalogs.

## Setup Details

### Existing Setup

Our current setup includes:

- **Flink Jobs**: Separate jobs for each domain (e.g., `Agreement`, `Party`) and deployment week (e.g., `w35`, `w41`).
- **MinIO Instances**: Dedicated instances for each week or deployment.
- **Trino**: A single instance configured with multiple catalogs pointing to each MinIO instance.

### Adding New Topics

To add new topics to the MAL:

1. **Identify the Flink Configuration**:
   - Locate the appropriate Flink YAML file in `infrastructure/flink`.

2. **Delete the Existing Flink Job**:
   ```bash
   kubectl delete Flink <flink-job-name>
   ```

3. **Clean Up Flink State in MinIO**:
   - Access MinIO console (e.g., `https://minio-url`).
   - Log in with `bf-database.sdp` credentials.
   - Navigate to the bucket corresponding to the Flink job.
   - Delete the `checkpoints` and `recovery` directories.
   - Delete the empty bucket via the MinIO console.

4. **Delete or Truncate Tables in Trino**:
   - Run the following for each related table:
     ```sql
     TRUNCATE TABLE iceberg.dbo.<table-name>;
     ```

5. **Update the Flink Configuration**:
   - Add the new topic to the `avro` list in the Flink YAML file.

6. **Deploy the Updated Flink Job**:
   ```bash
   kubectl apply -f infrastructure/flink/<flink-job-name>.yaml
   ```

### Adding Subscription Topics

For data originating from subscriptions:

1. **Create a Subscription Configuration**:
   - Add a YAML file in `infrastructure/subs` with a `domain` label:
     ```yaml
     metadata:
       labels:
         domain: <domain>
     ```

2. **Retrieve Topics from the Subscription**:
   - Run:
     ```bash
     kubectl get sub <subscription-name> -o json | jq '.status.remoteStatus["<week>"].output_topics'
     ```

3. **Add Topics to Flink Configuration**:
   - Include the retrieved topics in the Flink YAML file.

### Handling New Tryg360 Deployments

When deploying a new version of Tryg360:

1. **Verify Subscriptions**:
   - Ensure all subscriptions are healthy:
     ```bash
     kubectl get sub
     ```
   - Resolve any unhealthy subscriptions.

2. **Create MAL Configuration Files**:

   - **Create a New Directory**:
     - For the deployment week, create a directory named `wxx`.

   - **MinIO Configuration** (`wxx/minio.yaml`):
     ```yaml
     apiVersion: bi-factory.tryg.com/v2
     kind: DedicatedMinIO
     metadata:
       name: sdp-mal-wxx
       namespace: ws-sdp-nordic-group
     spec:
       credentials:
         name: bf-database.sdp
       metastore:
         enabled: true
       replicas: 12
     ```

   - **Trino Catalog Configuration**:

     - Instead of deploying a new Trino instance, add a new catalog to the existing Trino configuration:

     ```yaml
     # Update the existing Trino configuration
     spec:
       catalogs:
         - fromConfig:
             name: trino-catalog-sdp-mal-wxx
             key: iceberg.properties
           name: wxx
     ```

     - Alternatively, if a new `ConfigMap` is needed, deploy a minimal Trino instance to generate it:

     ```yaml
     apiVersion: bi-factory.tryg.com/v2
     kind: Trino
     metadata:
       name: sdp-mal-wxx
       namespace: ws-sdp-nordic-group
     spec:
       catalogs:
         - fromS3:
             credentials:
               name: bf-database.sdp
             metaStoreURL: thrift://bc-hive-meta-sdp-mal-wxx:9083
             s3URL: http://bc-minio-sdp-mal-wxx:9000
           name: iceberg
     ```

     - This creates the necessary `ConfigMap` for the new MinIO instance, which can then be referenced in the main Trino configuration.

   - **Flink Configuration**:
     - Copy from the previous week, updating names and `fromS3` references.
     - Remove existing topics under the `avro` list.
     - Retrieve new topics from subscriptions and add them to the Flink YAML files using `kubectl get sub -l domain=<domain> -o json | jq '.items[].status.remoteStatus["<week>"].output_topics' | jq -s 'add' | jq -n '[inputs] | unique | sort' >> infrastructure/wxx/flink_subs_<domain file>.yaml`

3. **Check for Topic Overlaps**:
   - Run the linter:
     ```bash
     ./golinter/flink --dir infrastructure/wxx
     ```
   - Resolve any overlaps by adjusting Flink configurations.

4. **Deploy the New Configuration**:
   ```bash
   kubectl apply -f infrastructure/wxx
   ```

### Updating the Trino Instance with New Catalogs

To include the new MinIO instance in the existing Trino setup:

1. **Create or Update ConfigMaps**:
   - Ensure that a `ConfigMap` for the new MinIO instance exists (e.g., `trino-catalog-sdp-mal-wxx`).

2. **Modify the Main Trino Configuration**:
   - Edit the `trino.yaml` file to include the new catalog:

   ```yaml
   apiVersion: bi-factory.tryg.com/v2
   kind: Trino
   metadata:
     name: sdp-mal
     namespace: ws-sdp-nordic-group
   spec:
     catalogs:
       - fromConfig:
           name: trino-catalog-sdp-mal-wxx
           key: iceberg.properties
         name: wxx
     # ... existing configuration ...
   ```

3. **Apply the Updated Trino Configuration**:
   ```bash
   kubectl apply -f infrastructure/trino.yaml
   ```

# Deployment
Through GitLab CI/CD, the infrastructure is deployed to the Kubernetes cluster.
Locally it can be deployed by running the following command:
```bash
kubectl apply -f infrastructure -R
```

## Best Practices and Rules

To ensure smooth operation of the MAL:

1. **Avoid Topic Overlaps**:
   - Do not use the same topic in multiple Flink jobs writing to the same MinIO instance.

2. **Enable `tablesNamedByTopic` for Raw Data**:
   - This setting ensures tables are named after topics, simplifying data management.

3. **Use Consistent Credentials**:
   - Utilize the same `bf-database.sdp` credentials for MinIO and Trino.

4. **Label Subscriptions**:
   - Include a `domain` label in subscription metadata to organize and manage topics effectively.

5. **Verify Topics Before Adding**:
   - Ensure new subscription topics are not already used in other Flink jobs.

6. **Monitor Subscription Health**:
   - Regularly check the health of subscriptions, especially after Tryg360 deployments.

7. **Consolidate Trino Catalogs**:
   - Use a single Trino instance with multiple catalogs to simplify querying across different MinIO instances.

8. **Consistent Naming Conventions**:
   - Use consistent naming for MinIO instances, Flink jobs, and Trino catalogs to prevent confusion.

9. **Clean Up Flink State Before Redeployment**:
   - Always clean up Flink state in MinIO before redeploying Flink jobs to prevent state conflicts.

## Conclusion

The Medium Abstraction Layer is integral to our data processing workflow, enabling efficient data ingestion and querying. By following this guide and adhering to best practices, you can manage and extend the MAL effectively, ensuring reliable data flow and analytics capabilities.

Remember to:

- **Regularly Run the Linter**: To prevent topic overlaps.
- **Monitor Subscriptions**: For any health issues.
- **Clean Up Flink State**: When updating Flink jobs.
- **Utilize the Trino Consolidation Trick**: Combine multiple catalogs into a single Trino instance for efficient querying.

By maintaining these practices, we ensure the robustness and scalability of our data processing architecture.

## Frequently Asked Questions

### Why Combine Multiple Trino Configurations into One?

- **Efficiency**: Reduces resource consumption by running a single Trino instance.
- **Simplicity**: Simplifies management and deployment processes.
- **Ease of Use**: Allows querying data from multiple MinIO instances without switching between Trino instances.

### How Do I Query Data from Different MinIO Instances in Trino?

- Use the catalog name assigned in the Trino configuration:

  ```sql
  -- Querying from MinIO instance w35
  SELECT * FROM w35.schema.table_name;

  -- Querying from MinIO instance w41
  SELECT * FROM w41.schema.table_name;
  ```

### What Happens if I Don't Clean Up Flink State Before Redeployment?

- **Potential Issues**: Flink jobs may fail due to conflicting states or corrupted checkpoints.
- **Best Practice**: Always delete the Flink job and clean up its state in MinIO before redeploying.

### How Can I Check for Topic Overlaps Across All Flink Jobs?

- Run the linter tool across the entire infrastructure directory:

  ```bash
  ./golinter/flink --dir infrastructure
  ```

- For specific deployments or weeks:

  ```bash
  ./golinter/flink --dir infrastructure/<week>
  ```

## References

- **Apache Flink Documentation**: [https://flink.apache.org/](https://flink.apache.org/)
- **MinIO Documentation**: [https://docs.min.io/](https://docs.min.io/)
- **Trino Documentation**: [https://trino.io/docs/current/](https://trino.io/docs/current/)
- **Iceberg Format**: [https://iceberg.apache.org/](https://iceberg.apache.org/)