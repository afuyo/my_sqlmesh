## Definition of Data Contracts:
- An agreed **interface** between the generators of data, and its consumers
- Setting **expectations** around that data
- Defining how the data should be **governed**
- Facilitating the **explicit** generation of quality data

## Requirements for SDP Contracts
- Data contracts are enforced at provider layer(shift left)
- Data contracts cover schemas and structure of the data
- Data contracts cover semantincs
- Data contracts cover data quality
- Data contracts cover data lineage
- Data contracts cover data security, privacy and data acess
- Data contracts cover SLOs
- Data contracts must be machine readable

## Example:
```yaml
 - name:  txagreementadministrativeactivity
     description: "Tryg extension (i.e. subtype of Agreement Activity).  An administrative activity related an agreement."
     owner: agreement_team@tryg.dk
     version: 1.0.0
     bifactory_path: hive.raw.txinsuranceagreementactivity
     primary_keys:
     columns:
          - name: txtypecode
            type: string
            description: "Local term code from data source (optional)."
            personal_data: false
            anonymization_method: None

          - name: typeName
            type: string
            description: "Indicates the name of the type the object belongs to. The typeName can be used to reduce inheritance structures for things that have the same attributes (to the organization) but different names. For example, instead of creating sub-types for every vehicle manufacturer, you can use typeName as a simple String to differentiate them. It's important to differentiate between typeName and Category. The former is a very simple means of identifying the class, while the latter is used to group classes of the same (or different) types."
            personal_data: false
            anonymization_method: None
            tests: ['assert_beda_bege', 'assert_tilb_tida','assert_fk_to_insuranceagreement']
          - name: name
            type: string
            description: "Official name of the activity"
            personal_data: true
            anonymization_method: MD5
```
### Implementation:

It is important that these contracts are machine readable, and can be enforced through IAC tools and CI/CD pipelines.
Tooling is not important at the moment and I suggest we start small YAML and JSON schemas, on top of existing AVRO schemas and Neo4j ACORD metadata.

Another important aspect is that, contracts should not hinder speed of producers nor consumers. High degree of autonomy is important at each layer.

For examaple, at BI-Factory layer we'd be much better of provided with raw tables consisting of raw payload+metadata(JSON-schema) letting us decide what is or is not breaking change.
