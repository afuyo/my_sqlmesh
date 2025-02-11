# KADL Version Upgrade

* Date: 2025-02-11

## Context and Problem Statement

Whenever we have new version from KADL(almost every month) then we have to reprocess all the data which takes around a week with multiple retries. And by doing this it blocks full environment which impacts developers and in future will impact all the data deliveries

## Decision Drivers

* No blocking of developers
* No blocking of data deliveries

## Considered Options

* blue/green deployment

## Decision Outcome

Chosen option: "blue/green deployment", because one of it can be active while other is being prepared with new data and final switch can happen as virtual update

so, we will have two catalogs for kadl data:

- blue
- green

And we will have sdp catalog which will store all the sqlmesh processed models

### Positive Consequences

* no blocking of environment
* no blocking of data deliveries
