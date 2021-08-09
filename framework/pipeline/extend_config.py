import os
import re
import logging
import yaml
import sys

def gen_snapshooter_yaml(namespace, app):
    return f"""apiVersion: apps/v1
kind: Deployment
metadata:
  name: snapshooter
  labels:
    app: snapshooter
spec:
  selector:
    matchLabels:
      app: snapshooter
  replicas: 1
  template:
    metadata:
      labels:
        app: snapshooter
    spec:
      containers:
      - image: "capcr.azurecr.io/bi-factory/{namespace}/snapshooter/{app}:dev"
        name: snapshooter
        imagePullPolicy: Always
        resources:
          limits:
            cpu: 3
            memory: 6Gi
          requests:
            cpu: 0.2
            memory: 0.2Gi
        envFrom:
        - secretRef:
            name: snapshooter
        - secretRef:
            name: bf-kafka
      imagePullSecrets:
        - name: wecapacrdev001-azurecr-io-pull-secret
        """

APP = sys.argv[-3]
KAFKA_USERNAME = sys.argv[-2]
NAMESPACE = sys.argv[-1]
app_standardized = APP.lower().replace("-", "_")
app = APP

if root_folders is not None:
        
    for _, _, filenames in os.walk("./" + app):
        files = filenames
        inferred_filename = None  # bicomponent file
        for file in files:
            if file.lower() == "config.yaml":
                inferred_filename = file
        break
    if inferred_filename is None:
        logging.info(f"No files matching config.yaml was detected in folder {app} - skipping")
        break

    # check folder name == project.name
    with open(f"{app}/{inferred_filename}", 'r') as stream:
        try:
            bicomponent = yaml.safe_load(stream)
        except yaml.YAMLError as exc:
            print(exc)
            exit(1)

    project_name = bicomponent['spec']['project']['name']  # throw if these keys are not present

    
    if 'queries' in os.listdir("./" + app):
        sub_topics = [f"{KAFKA_USERNAME}.{project_name}-snapshooter-{x.split('.')[0]}"[:255] for x in os.listdir(os.path.join('.', app, 'queries')) if '.gql' in x]
        if len(sub_topics) == 0:
            continue
        elif bicomponent['spec']['kafka']['topics']['avro'] is None:
            bicomponent['spec']['kafka']['topics']['avro'] = sub_topics
        else:
            bicomponent['spec']['kafka']['topics']['avro'].extend(sub_topics)

        print(f"Writing to {app}/{inferred_filename}")
        print(bicomponent)
        with open(f"{app}/{inferred_filename}", "w") as f:
            yaml.dump(bicomponent, f)
        
        snapshooter_yaml = gen_snapshooter_yaml(NAMESPACE, app_standardized)
        print(f"Writing to {app}/snapshooter.yaml")
        print(snapshooter_yaml)
        with open(f"{app}/snapshooter.yaml", "w") as f:
            yaml.dump(snapshooter_yaml, f)
            
        

