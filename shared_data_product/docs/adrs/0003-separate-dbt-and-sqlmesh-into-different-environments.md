# Separate Dbt and SQLMesh into Different Environments

## Context and Problem Statement

Currently, SQLMesh is in an early, experimental phase where we are testing and refining workflows, cross-domain collaboration, DataOps processes, code contribution guidelines, and infrastructure changes in alignment with medium abstraction layer (MAL) principles. This development and experimentation are currently hosted within a single production environment.

The goal of the dbt setup is to ensure stable, reliable data product deliveries for consumers. However, SQLMesh’s current experimental phase conflicts with the dbt requirement for a stable production environment, as the exploratory nature of SQLMesh at this stage introduces a higher likelihood of disruptive changes. Without careful separation, this could lead to unpredictable impacts on the production stability required by dbt.

To address these challenges and support the project's eventual transition to stability, we evaluated three options

## Considered Options

* Move dbt code to a separate GitLab repository but deploy it on the same Kubernetes production (k8s prod, currently Thor) cluster as a separate component.
* Keep dbt code in the same GitLab repository but deploy it on a separate Kubernetes development (k8s dev currently Khors) cluster.
* Maintain the current setup, using mitigations to manage conflicts and risks impacting production stability.

## Decision Outcome

Chosen option: "Keep dbt code in the same GitLab repository but deploy it on a separate Kubernetes development (k8s dev currently Khors) cluster.", because - Production Stability: Deploying dbt on a separate development cluster isolates it from SQLMesh’s experimental activities, ensuring the stability of dbt’s production data products while SQLMesh undergoes its early, exploratory phase.
- Future Flexibility: Retaining dbt and SQLMesh within the same repository supports a smoother migration path if SQLMesh becomes production-ready and stable enough to replace dbt, allowing for easier consolidation of both environments in the future.
- Risk Mitigation: Isolating SQLMesh’s experimental changes into a separate environment minimizes the likelihood of production disruptions for dbt, achieving a better balance between innovation and stability.
