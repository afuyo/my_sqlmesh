import os
import re
import logging
import yaml
import sys

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))

blacklist = ["tmp", "framework", "sample_project"]
root_folders = None

p = re.compile('([a-zA-Z]+(?:_-[a-zA-Z]+)*)')  # words with underscore and -, starting with a character

for _, dirs, _ in os.walk('.'):
    root_folders = [x for x in dirs if (x not in blacklist) and p.match(x)]
    break

if root_folders is not None:
    for app in root_folders:
        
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

        KAFKA_USERNAME = sys.argv[-2]
        COMMIT_SHA = sys.argv[-1]
        if 'queries' in os.listdir("./" + app):
            sub_topics = [f"{KAFKA_USERNAME}.{project_name}-{x.split('.')[0]}-{COMMIT_SHA}"[:255] for x in os.listdir(os.path.join('.', app, 'queries')) if '.gql' in x]
            if sub_topics == []:
                continue
            elif bicomponent['spec']['kafka']['topics']['avro'] is None:
                bicomponent['spec']['kafka']['topics']['avro'] = sub_topics
            else:
                bicomponent['spec']['kafka']['topics']['avro'].extend(sub_topics)

            print(f"Writing to {app}/{inferred_filename}")
            print(bicomponent)
            with open(f"{app}/{inferred_filename}", "w") as f:
                yaml.dump(bicomponent, f)
            

        

