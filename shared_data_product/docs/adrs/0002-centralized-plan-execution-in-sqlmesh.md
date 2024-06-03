# Centralized Plan Execution in SQLMesh

* Status: accepted
* Deciders: Matilde Goul Dueholm, Per Jensen, Balpreet Singh, Artur Mrozowski
* Date: 2024-06-03

Technical Story: https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory-projects/shared-data-product/-/issues/53

## Context and Problem Statement

In our SQLMesh setup, each developer is currently allowed to execute the `plan` command from their branch. This command merges all changes and creates a production version of the environment. This decentralized approach can lead to unintended and potentially disruptive changes being merged into production. To mitigate this risk, we need a more controlled and reliable method for executing the `plan` command.

## Decision Drivers

* Governance: Implement a less invasive governance model that still provides oversight.
* Flexibility: Allow developers to work with a high degree of flexibility and freedom.
* Responsibility: Encourage a high degree of responsibility among developers.
* Risk Mitigation: Reduce the risk of unintended changes being merged into production, though not guaranteeing 100% elimination of errors.

## Considered Options

* Centralized Execution by GitLab Runner (Exclusive)
* Developer Reliance on GitLab Runner (Preferred)

## Decision Outcome

Chosen option: "Centralized Execution by GitLab Runner", because it implements a governance model that balances control with flexibility and responsibility.

### Positive Consequences

* it fosters a culture of accountability and allows developers to retain a high degree of operational freedom.

### Negative Consequences

* does not guarantee that mistakes will be entirely avoided
