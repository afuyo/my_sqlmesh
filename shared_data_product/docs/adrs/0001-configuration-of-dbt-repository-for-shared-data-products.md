# Configuration of Dbt Repository for Shared Data Products

* Status: proposed
* Date: 2023-09-11

Technical Story: https://gitlab.devops.prdroot.net/service/dwh/edh/common-definitions-edh20/-/issues/43

## Context and Problem Statement

We ar cuurrently in the process of establishing a shared data products strategy for our data analytics and transformation processes. We are using the data build tool(dbt) as our primary tool for managing transformations and models. We have evaluated three possible strategies for organizing our dbt code repositories:

## Decision Drivers

* Simplicity:
* Consistency&Collaboration
* Transparency&Lineage
* Maintainability of data products across the orgainization

## Considered Options

* Shared Mono Repo
* Mulit Repos with On Shared Repository
* Completely Separate Repos

## Decision Outcome

Chosen option: "Shared Mono Repo", because it is easy to maintain and share code.

### Positive Consequences

* Simplicity in Managment: Easier management of dbt code, resulting in improved development and deployment workflows.
* Consistency and Collaboration: Enhanced consistency and standards across the entire organization and improved collaboration. Shared knowledge model and business definitions

### Negative Consequences

* Potential Growth of Complexity: The possibility of a growing complexit and interdependencies, which we will address following the boundaries of business capabilities and subject areas.
* Performance of CI/CD: Mitigated by following community best practices e.g, Slim CI

## Links

* https://gitlab.devops.prdroot.net/service/dwh/edh/common-definitions-edh20/-/issues/43
