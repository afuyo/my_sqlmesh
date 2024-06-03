# Authorization for Shared Data Products

* Status: Proposed
* Date: 2023-08-16

Technical Story: https://gitlab.devops.prdroot.net/service/dwh/edh/factories/bi-factory/-/issues/369

## Context and Problem Statement

Data products must allow different users to see different subsets of data, eg., manager can see everything, sale agent only transactions he/she was part of. 
Row-Level Security(RLS) 
* Granularity: : Operates at the individual row level within a table.
* Dynamic Restrictions: Access to data can be based on dynamic conditions, such as user attributes or runtime factors.
* Data Segregation: Especially useful in multi-tenant databases where each user or tenant should only see their specific rows of data.
* Complexity: Can be more complex to set up and maintain due to the need for defining access conditions for individual rows.
* Visibility: Users might see different sets of rows in the same table based on security policies.


Role-Base Access Control (RBAC) 
* Granularity: Operates at a broader level, focusing on permissions for whole tables, databases, or other resources.
* Static Roles & Permissions: Permissions are assigned to roles, and users are then assigned these roles, simplifying management.
* Administrative Efficiency: Easier to manage, especially with many users, since users inherit permissions from roles.
* Scalability: As users are added, they can be assigned to roles without customizing individual permissions.
* Visibility: Users with the same role typically see the same data and have the same permissions.

## Decision Drivers

* Ease of implementation and maintanace

## Considered Options

* RBAC
* RLS

## Decision Outcome

Chosen option: "RBAC", because it fits nicely into current tech stack

### Positive Consequences

* Static Roles
* Administrative Efficiency
* Scalability

### Negative Consequences

* Granularity pushed down to reporting layer
