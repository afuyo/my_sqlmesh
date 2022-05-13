import os
import re
import logging
import yaml

from root_file import ROOT_DIR

blacklist = ["tmp", "framework", "sample_project"]
root_folders = None

p = re.compile(r'(^[a-zA-Z](?:[\-\w]+)*$)')  # words with underscore and -, starting with a character
for _, dirs, _ in os.walk(ROOT_DIR):
    root_folders = [x for x in dirs if (x not in blacklist) and p.match(x)]
    break

with open("./header.yaml", "r") as f:
    build_spec = f.read()

if root_folders is not None:
    for app in root_folders:
        inferred_filename = None
        for _, _, filenames in os.walk(ROOT_DIR + "/" + app):
            files = filenames
            inferred_filename = None  # bicomponent file
            for f in files:
                if f.lower() == "config.yaml" or f.lower() == "bicomponent.yaml":
                    inferred_filename = f
                    break
            # hack to get the filenames with os.walk?
            # presumably we don't want to dive more than 1 level here at least
            break
        if inferred_filename is None:
            logging.info(f"No files matching config.yaml was detected in folder {app} - skipping")
            #            break   #STATSDB: If first app in root_folders does not have a config.yaml,
            #            then no pipelines are generated for any app...
            continue  # STATSDB: Skips this app and proceeds with the next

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
    - docker build --build-arg APP={app} -f framework/project_wrapper/Dockerfile -t "$imageName:$IMG_TAG" .
    - docker push "$imageName" 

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
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - echo $NAMESPACE
   - image=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
   - python3 framework/pipeline/template_config.py {app} $image
   - kubectl apply -f {app}/
  artifacts:
    paths:
      - {app}/*.yaml
    expire_in: 1 week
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
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - echo $NAMESPACE
   - image=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
   - python3 framework/pipeline/template_config.py {app} $image
   - kubectl apply -f {app}/
  artifacts:
    paths:
      - {app}/*.yaml
    expire_in: 1 week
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
   - *apply_kafka_secret
   - *apply_gitlab_token
   - *apply_snapshooter_secret
   - export NAMESPACE=$(kubectl --kubeconfig kubeconfig config view --output 'jsonpath={{..namespace}}')
   - echo $NAMESPACE
   - image=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
   - python3 framework/pipeline/template_config.py {app} $image
   - kubectl apply -f {app}/
  artifacts:
    paths:
      - {app}/*.yaml
    expire_in: 1 week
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
    - kubectl delete -f {app}/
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
    - kubectl delete -f {app}/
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
    - kubectl delete -f {app}/
  when: manual
        """
        build_spec += job
else:
    print("Failed to initialize root_folders")

with open("generated-config.yml", "w") as f:
    f.write(build_spec)
