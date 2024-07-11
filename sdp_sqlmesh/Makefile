include config/dev.env
-include config/secret.env

.EXPORT_ALL_VARIABLES:

ENV?=dev
IMAGE?=IMAGENAME:v1
CMD?=sqlmesh --help

ifeq ($(CI_COMMIT_REF_NAME),)
  branch_name := $(shell git rev-parse --abbrev-ref HEAD)
else
  branch_name := $(CI_COMMIT_REF_NAME)
endif

test:
	sqlmesh test -v

plan-vdenv:
	sqlmesh plan -v $(branch_name)

apply-vdenv:
	sqlmesh plan -v --no-prompts --skip-tests --auto-apply $(branch_name)

diff:
	sqlmesh diff prod || true

plan:
	sqlmesh plan -v

apply:
	sqlmesh plan --skip-tests --auto-apply

run:
	sqlmesh run

docs:
	sqlmesh ui --mode docs

migrate:
	sqlmesh migrate

cronjob:
	@cd deployments/cronjob/overlays/$(ENV)/ && \
	kustomize edit set image IMAGENAME=$(IMAGE) && \
	kustomize build --load-restrictor='LoadRestrictionsNone'

execute:
	$(CMD)
