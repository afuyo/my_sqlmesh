import os
import re
import logging
import yaml

from root_file import ROOT_DIR

blacklist = ["tmp", "framework", "sample_project"]
root_folders = None

p = re.compile('([a-zA-Z]+(?:_-[a-zA-Z]+)*)')  # words with underscore and -, starting with a character
for _, dirs, _ in os.walk(ROOT_DIR):
    root_folders = [x for x in dirs if (x not in blacklist) and p.match(x)]
    break

build_spec = """
variables:
  DOCKER_API_VERSION: "1.39"
  DOCKER_HOST: tcp://docker:2375/
  DOCKER_DRIVER: overlay2
  DOCKER_REGISTRY: "capcr.azurecr.io"

  PROJECT_PREFIX: "bi-factory"

services:
    - name: docker:18.09.7-dind
      command:
        - /bin/sh
        - -c
        - |
            apk update && apk add openssl
            mkdir -p /etc/docker/certs.d/capcr.azurecr.io
            openssl s_client -connect capcr.azurecr.io:443 -showcerts </dev/null 2>/dev/null | openssl x509 -outform PEM > /etc/docker/certs.d/capcr.azurecr.io/ca.crt
            dockerd-entrypoint.sh || exit

  
.init_k8s: &init_kubeconfig
  - az login --service-principal -u $CLIENT_ID -p $CLIENT_SECRET --tenant $KV_TENANT_ID
  - az keyvault secret show --vault-name $KEYVAULT_NAME --name aks-kubeconfig | jq '.value' --raw-output > kubeconfig
  - export KUBECONFIG=$KUBECONFIG:kubeconfig
  
.job_template: &job_definition
  image: $RUNNER_IMAGE
  tags:
    - cap
    - docker-pool

.apply_kafka_secret: &apply_kafka_secret
  - KAFKA_USER=$(az keyvault secret show --vault-name $KEYVAULT_NAME --name kafka-username | jq .value --raw-output)
  - KAFKA_PASSWORD=$(az keyvault secret show --vault-name $KEYVAULT_NAME --name kafka-password | jq .value --raw-output)
  - BOOTSTRAP_SERVERS=$(bash framework/pipeline/convert_group_to_env_bootstrap.sh) # will attempt to infer from group variables
  - kubectl create secret generic bf-kafka --from-literal=sasl_username=$KAFKA_USER --from-literal=sasl_password=$KAFKA_PASSWORD --from-literal=bootstrap_servers=$BOOTSTRAP_SERVERS --dry-run=client -o yaml | kubectl apply -f -

.apply_gitlab_token: &apply_gitlab_token
  - sh framework/pipeline/apply_gitlab.sh

.apply_snapshooter_secret: &apply_snapshooter_secret
  - kubectl create secret generic snapshooter --from-literal=CLIENT_ID=${TRYG360_CLIENT_ID} --from-literal=CLIENT_SECRET=${TRYG360_CLIENT_SECRET} --from-literal=SCOPE=${SCOPE} --from-literal=TOKEN_URL=${TOKEN_URL} --from-literal=API_URL=${API_URL} --from-literal=BATCH_SIZE=${BATCH_SIZE} --dry-run=client -o yaml | kubectl apply -f -


stages:
  - pre_build
  - build
  - deploy
  - delete
  
ph_empty_step:
  <<: *job_definition
  stage: delete
  only:
    refs:
      - master
  script:
    - echo "placeholder in case no jobs, will fail pipeline otherwise"
"""

if root_folders is not None:
    for app in root_folders:
        for _, _, filenames in os.walk(ROOT_DIR + "/" + app):
            files = filenames
            inferred_filename = None  # bicomponent file
            for file in files:
                if file.lower() == "config.yaml":
                    inferred_filename = file
            break
        if inferred_filename is None:
            logging.info(f"No files matching config.yaml was detected in folder {app} - skipping")
#            break   #STATSDB: If first app in root_folders does not have a config.yaml, then no pipelines are generated for any app...
            continue #STATSDB: Skips this app and proceeds with the next

        # check folder name == project.name
        with open(f"{app}/{inferred_filename}", 'r') as stream:
            try:
                bicomponent = yaml.safe_load(stream)
            except yaml.YAMLError as exc:
                print(exc)
                exit(1)
        project_name = bicomponent['spec']['project']['name']  # throw if these keys are not present

        with open("generated-config.yml", "w") as f:
            f.write(build_spec)

        if app != project_name:
            raise Exception(f"the folder name of the root level folder needs to be "
                            f"equal to the BIComponent.spec.name - received root_folder={app}, spec.project.name={project_name}")
        
        app_standardized = app.lower().replace("-", "_")
        trigger_snapshooter = False
        if 'queries' in os.listdir("./" + app):
            trigger_snapshooter = (len([x for x in os.listdir(os.path.join('.', app, 'queries')) if '.gql' in x])>0)
        # this needs to be indented this way to generate correct yaml..
        job = f"""
build_project_image_{app}: 
  <<: *job_definition
  stage: build
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  environment:
    name: dev 
  script:
    - *init_kubeconfig
    - echo $ACR_USERNAME
    - echo $DOCKER_REGISTRY
    - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
    - echo $NAMESPACE
    - docker login -u $ACR_USERNAME -p $ACR_PASSWORD $DOCKER_REGISTRY
    - imageName=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
    - IMG_TAG=$CI_COMMIT_SHA
    - docker build --build-arg APP={app} -f framework/project_wrapper/Dockerfile -t "$imageName:$IMG_TAG" -t "$imageName:dev" .
    - docker push "$imageName" #--all-tags  # old clients should push all by default
    {f'''- snapshooterImageName=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/snapshooter/{app_standardized} 
    - docker build --build-arg APP={app} --build-arg COMMIT=$CI_COMMIT_SHA -f framework/custom_containers/Dockerfile -t "$snapshooterImageName:$IMG_TAG" -t "$snapshooterImageName:dev" .
    - docker push "$snapshooterImageName"''' if trigger_snapshooter else ""}

deploy_dev_{app}:
  <<: *job_definition
  stage: deploy
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  environment:
    name: dev 
  script:
   - *init_kubeconfig
   - export ENV=dev
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - python3 framework/pipeline/extend_config.py {app} $KAFKA_USER $NAMESPACE
   - kubectl apply -f {app}/{inferred_filename}
   - test -f {app}/snapshooter.yaml && kubectl apply -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
   {f'''
  artifacts:
    paths:
      - {app}/snapshooter.yaml
    expire_in: never
    ''' if trigger_snapshooter else ""}
  when: manual

deploy_test_{app}:
  <<: *job_definition
  stage: deploy
  only:
    refs:
      - master
    changes:
      - {app}/**/*
  environment:
    name: test
  script:
   - *init_kubeconfig
   - export ENV=test
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - python3 framework/pipeline/extend_config.py {app} $KAFKA_USER $NAMESPACE
   - imageName=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
   - docker login -u $ACR_USERNAME -p $ACR_PASSWORD $DOCKER_REGISTRY
   - docker pull $imageName:$CI_COMMIT_SHA
   - docker tag $imageName:$CI_COMMIT_SHA $imageName:test
   - docker push $imageName:test
   - kubectl apply -f {app}/{inferred_filename}
   - test -f {app}/snapshooter.yaml && kubectl apply -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
   {f'''
  artifacts:
    paths:
      - {app}/snapshooter.yaml
    expire_in: never
    ''' if trigger_snapshooter else ""}
  when: manual

deploy_prod_{app}:
  <<: *job_definition
  stage: deploy
  only:
    refs:
      - master
    changes:
      - {app}/**/*
  environment:
    name: prod
  script:
   - *init_kubeconfig
   - export ENV=prod
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - python3 framework/pipeline/extend_config.py {app} $KAFKA_USER $NAMESPACE
   - imageName=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
   - docker login -u $ACR_USERNAME -p $ACR_PASSWORD $DOCKER_REGISTRY
   - docker pull $imageName:$CI_COMMIT_SHA
   - docker tag $imageName:$CI_COMMIT_SHA $imageName:prod
   - docker push $imageName:prod
   - kubectl apply -f {app}/{inferred_filename}
   - test -f {app}/snapshooter.yaml && kubectl apply -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
   {f'''
  artifacts:
    paths:
      - {app}/snapshooter.yaml
    expire_in: never
    ''' if trigger_snapshooter else ""}
  when: manual

delete_dev_{app}: # cleans up everything
  <<: *job_definition
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  stage: delete
  environment:
    name: dev
  script:
    - *init_kubeconfig
    - test -f {app}/snapshooter.yaml && kubectl delete -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
    - test -f {app}/snapshooter.yaml && kubectl wait --for=delete pod -l app=snapshooter --timeout=300s || echo "Ready to delete project image"
    - kubectl delete -f {app}/{inferred_filename}
  when: manual

delete_test_{app}: # cleans up everything
  <<: *job_definition
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  stage: delete
  environment:
    name: test
  script:
    - *init_kubeconfig
    - test -f {app}/snapshooter.yaml && kubectl delete -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
    - test -f {app}/snapshooter.yaml && kubectl wait --for=delete pod -l app=snapshooter --timeout=300s || echo "Ready to delete project image"
    - kubectl delete -f {app}/{inferred_filename}
  when: manual

delete_prod_{app}: # cleans up everything
  <<: *job_definition
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  stage: delete
  environment:
    name: prod
  script:
    - *init_kubeconfig
    - test -f {app}/snapshooter.yaml && kubectl delete -f {app}/snapshooter.yaml  || echo "No snapshooter.yaml"
    - test -f {app}/snapshooter.yaml && kubectl wait --for=delete pod -l app=snapshooter --timeout=300s || echo "Ready to delete project image"
    - kubectl delete -f {app}/{inferred_filename}
  when: manual
        """
        build_spec += job
else:
    print("Failed to initialize root_folders")

with open("generated-config.yml", "w") as f:
    f.write(build_spec)
