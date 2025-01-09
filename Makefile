ENV?=prod
IMAGE?=IMAGENAME:v1
PROJ_PATH:=sdp_sqlmesh
DOMAIN?=
LAYER_ALLOWED:=rhs enr int

include config/$(ENV).env
-include config/secret.env

.EXPORT_ALL_VARIABLES:

ifeq ($(CI_COMMIT_REF_NAME),)
  branch_name := $(shell git rev-parse --abbrev-ref HEAD)
else
  branch_name := $(CI_COMMIT_REF_NAME)
endif

install:
	poetry install
	poetry run pre-commit install

test:
	poetry run sqlmesh -p $(PROJ_PATH) test -v

check-branch:
	@if [ "$(branch_name)" = "master" ]; then \
		echo "use feature branch"; \
		exit 1; \
	fi

plan-vdenv: check-branch
	poetry run sqlmesh -p $(PROJ_PATH) plan -v $(branch_name)

apply-vdenv: check-branch
	poetry run sqlmesh -p $(PROJ_PATH) plan -v --no-prompts --skip-tests --auto-apply $(branch_name)

format:
	git diff --name-only --diff-filter=d | grep $(PROJ_PATH)/ | xargs -d '\n' poetry run sqlmesh -p $(PROJ_PATH) format --append-newline

run-pre-commit:
	poetry run pre-commit run --all-files

diff:
	poetry run sqlmesh -p $(PROJ_PATH) diff prod || true

plan:
	poetry run sqlmesh -p $(PROJ_PATH) plan -v

apply:
	poetry run sqlmesh -p $(PROJ_PATH) plan --skip-tests --auto-apply

run:
	poetry run sqlmesh -p $(PROJ_PATH) run

docs:
	poetry run sqlmesh -p $(PROJ_PATH) ui --mode docs

create-metadata-layer:
	poetry run python $(PROJ_PATH)/create_metadata_layer.py

create-schema-registry:
	poetry run python $(PROJ_PATH)/create_schema_registry.py

generate-%:
	$(if $(filter $*, $(LAYER_ALLOWED)),,@echo "$* layer does not exist, use either: $(LAYER_ALLOWED)" && exit 1)
	@if [ -z "$(DOMAIN)" ]; then echo "missing required parameter DOMAIN"; exit 1; fi && \
	poetry run python $(PROJ_PATH)/scripts/codegen/generate_$*.py --domain $(DOMAIN)
	@$(MAKE) format
	@poetry run ruff format $(PROJ_PATH)/models

generate-topics-%:
	poetry run python $(PROJ_PATH)/scripts/codegen/generate_topics_$*.py --domain $(DOMAIN)
	@$(MAKE) format

dbt-docs:
	cd sdp/scripts/transform/shared_data_product/ && \
	dbt deps && \
	dbt docs generate && \
	dbt docs serve

clean:
	rm -rf .venv .ruff_cache logs $(PROJ_PATH)/.cache

exec:
	@read -p "" CMD; poetry run $$CMD

migrate:
	poetry run sqlmesh -p $(PROJ_PATH) migrate

cronjob:
	@cd $(PROJ_PATH)/deployments/cronjob/overlays/$(ENV)/ && \
	kustomize edit set image IMAGENAME=$(IMAGE) && \
	kustomize build --load-restrictor='LoadRestrictionsNone'


-include kafkaui/secret.env

.PHONY: kafkaui

kafkaui:
	sed \
	-e 's/{{sasl_password_dev}}/$(sasl_password_dev)/g' \
	-e 's/{{sasl_password_prod}}/$(sasl_password_prod)/g' \
	-e 's/{{truststore_pass}}/$(truststore_pass)/g' \
	kafkaui/config.template.yml > kafkaui/config.yml
	docker compose -f kafkaui/kafka_ui_sasl.yaml up --force-recreate

export:
	poetry run python extractor/commission/main.py
