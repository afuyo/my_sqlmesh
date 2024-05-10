import os
import re

from root_file import ROOT_DIR

blacklist = ["tmp", "framework", "sample_project"]
root_folders = None

p = re.compile(r'(^[a-zA-Z](?:[\-\w]+)*$)')  # words with underscore and -, starting with a character
for _, dirs, _ in os.walk(ROOT_DIR):
    root_folders = [x for x in dirs if (x not in blacklist) and p.match(x)]
    break

with open(f"{ROOT_DIR}/framework/pipeline/header.yaml", "r") as f:
    build_spec = f.read()

if root_folders is not None:
    for app in root_folders:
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
    - export NAMESPACE=$(kubectl --kubeconfig $k8sconf config view --output 'jsonpath={{..namespace}}')
    - echo $NAMESPACE
    - docker login -u $ACR_USERNAME -p $ACR_PASSWORD $DOCKER_REGISTRY
    - imageName=$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized} 
    - IMG_TAG=$CI_COMMIT_SHA
    - docker build --build-arg APP={app} -f framework/project_wrapper/Dockerfile -t "$imageName:$IMG_TAG" .
    - docker push "$imageName" 
        """
        for env in ["dev", "test", "prod"]:
            job += f"""
deploy_{env}_{app}:
  <<: *job_definition
  stage: deploy
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  environment:
    name: {env} 
  script:
   - *init_kubeconfig
   - *apply_kafka_secret
   - *apply_gitlab_token
   
   - export PYTHONPATH="$PYTHONPATH:."
   - export NAMESPACE=$(kubectl --kubeconfig $k8sconf config view --output 'jsonpath={{..namespace}}') && echo $NAMESPACE
   - image="$DOCKER_REGISTRY/$PROJECT_PREFIX/$NAMESPACE/{app_standardized}:$CI_COMMIT_SHA"
   - python3 framework/pipeline/template_config.py {app} $image
   
   - kubectl --kubeconfig $k8sconf apply -f {app}/

   - while [[ $(kubectl --kubeconfig $k8sconf get pods trino-coord-{app}-0 -o 'jsonpath={{..status.conditions[?(@.type=="Ready")].status}}') != "True" ]]; do echo "waiting..." && sleep 10; done
   - | 
     kubectl --kubeconfig $k8sconf patch configmap trino-catalog-{app} --type=merge -p '{{"data": {{"oracle.properties": "connector.name=oracle\\n connection-url=jdbc:oracle:thin:@//'$ORA_STG_HOST':1521/'$ORA_STG_DSVC'\\n connection-user='$ORA_STG_USER'\\n connection-password='$ORA_STG_PASS'\\n oracle.number.default-scale=0\\n"}}}}'
   - kubectl --kubeconfig $k8sconf delete pod -l bicomponent_cr={app} -l deployment_type=trino

  artifacts:
    paths:
      - {app}/*.yaml
    expire_in: 1 week
  when: manual

delete_{env}_{app}: # cleans up everything
  <<: *job_definition
  only:
    refs:  
      - master
    changes:
      - {app}/**/*
  stage: delete
  environment:
    name: {env}
  script:
    - *init_kubeconfig
    - kubectl --kubeconfig $k8sconf delete -f {app}/
  when: manual
"""
        build_spec += job
else:
    print("Failed to initialize root_folders")

with open("generated-config.yml", "w") as f:
    f.write(build_spec)
