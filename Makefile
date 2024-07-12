include sdp_sqlmesh/config/dev.env
-include sdp_sqlmesh/config/secret.env

.EXPORT_ALL_VARIABLES:

ENV?=dev
IMAGE?=IMAGENAME:v1
CMD?=sqlmesh --help
PROJ_PATH:=sdp_sqlmesh

ifeq ($(CI_COMMIT_REF_NAME),)
  branch_name := $(shell git rev-parse --abbrev-ref HEAD)
else
  branch_name := $(CI_COMMIT_REF_NAME)
endif

test:
	sqlmesh -p $(PROJ_PATH) test -v

format:
	sqlmesh -p $(PROJ_PATH) format --append-newline

plan-vdenv:
	sqlmesh -p $(PROJ_PATH) plan -v $(branch_name)

apply-vdenv:
	sqlmesh -p $(PROJ_PATH) plan -v --no-prompts --skip-tests --auto-apply $(branch_name)

diff:
	sqlmesh -p $(PROJ_PATH) diff prod || true

plan:
	sqlmesh -p $(PROJ_PATH) plan -v

apply:
	sqlmesh -p $(PROJ_PATH) plan --skip-tests --auto-apply

run:
	sqlmesh -p $(PROJ_PATH) run

docs:
	sqlmesh -p $(PROJ_PATH) ui --mode docs

migrate:
	sqlmesh -p $(PROJ_PATH) migrate

cronjob:
	@cd sdp_sqlmesh/deployments/cronjob/overlays/$(ENV)/ && \
	kustomize edit set image IMAGENAME=$(IMAGE) && \
	kustomize build --load-restrictor='LoadRestrictionsNone'

dbt-docs:
	cd sdp/scripts/transform/shared_data_product/ && \
	dbt deps && \
	dbt docs generate && \
	dbt docs serve

execute:
	$(CMD)
