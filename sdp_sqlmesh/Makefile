include config/dev.env
-include config/secret.env

.EXPORT_ALL_VARIABLES:

branch_name := $(shell git rev-parse --abbrev-ref HEAD)

plan-prod:
	sqlmesh plan

apply-prod:
	sqlmesh plan --auto-apply

plan:
	sqlmesh plan $(branch_name)

run-prod:
	sqlmesh --debug run

ui:
	sqlmesh ui --mode docs
