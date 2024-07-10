include config/dev.env
-include config/secret.env

.EXPORT_ALL_VARIABLES:

CMD?=sqlmesh --help
IMAGE?=REPLACE-ME:149
ENV?=dev

ifeq ($(CI_COMMIT_REF_NAME),)
  branch_name := $(shell git rev-parse --abbrev-ref HEAD)
else
  branch_name := $(CI_COMMIT_REF_NAME)
endif

test:
	sqlmesh test -v

plan:
	sqlmesh plan -v $(branch_name)

apply-vdenv:
	sqlmesh plan -v --no-prompts --skip-tests --auto-apply $(branch_name)

diff:
	sqlmesh diff prod || true

plan-prod:
	sqlmesh plan -v

apply-prod:
	sqlmesh plan --skip-tests --auto-apply

run-prod:
	sqlmesh --debug run

ui:
	sqlmesh ui --mode docs

migrate:
	sqlmesh migrate

run:
	$(CMD)

cronjob:
	@cd deployments/cronjob/overlays/$(ENV)/ && \
	kustomize edit set image REPLACE-ME=$(IMAGE) && \
	kustomize build --load-restrictor='LoadRestrictionsNone'
