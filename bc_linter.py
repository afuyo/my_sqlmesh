import json
import sys

import yaml

"""
Simple error checker for BIComponent yaml files. Keep in mind this might not give you an exhaustive list of problems,
but should at least catch the most common ones.

Usage: 
Install PyYaml if you don't have it:
pip install --proxy tcsproxy:8080 --trusted-host pypi.org --trusted-host pypi.python.org --trusted-host files.pythonhosted.org --default-timeout=1000 pyyaml

Run this file with Python (change the sample_project to your folder name):
python -m bc_linter sample_project/Config.yaml
"""


def pprint(d):
    print(json.dumps(d, indent=4, sort_keys=True))


def print_file_as_json(fp):
    with open(f"{fp}", 'r') as stream:  # relative path - assumes this script is run in project root
        try:
            y = yaml.safe_load(stream)
            pprint(y)
        except yaml.YAMLError as exc:
            print(exc)
            exit(1)


def print_potential_problems(fp):
    with open(f"{fp}", 'r') as stream:  # relative path - assumes this script is run in project root
        try:
            y = yaml.safe_load(stream)
        except yaml.YAMLError as exc:
            print(exc)
            exit(1)
    if "spec" not in y.keys():
        print("Spec missing at root level")
    else:
        if "project" not in y['spec'].keys():
            print("spec.project is missing")
        else:
            if "name" not in y['spec']['project'].keys():
                print("spec.project.name is missing")

        if "kafka" not in y['spec'].keys():
            print("spec.kafka is missing")
        else:
            if "topics" not in y['spec']['kafka'].keys():
                print("spec.kafka.topics is missing")
            else:
                if "avro" not in y['spec']['kafka']['topics'].keys():
                    print("spec.kafka.topics.avro is missing")
                    num_keys = len(y['spec']['kafka']['topics'].keys())
                    if num_keys > 1:
                        print(
                            f"Received more keys than expected in spec.kafka.topics, expected 1 - received {num_keys}")
                else:
                    if not isinstance(y['spec']['kafka']['topics']['avro'], list):
                        print("spec.kafka.topics.avro is not a list")
                    num_items = len(y['spec']['kafka']['topics']['avro'])
                    if num_items == 0:
                        print("spec.kafka.topics.avro is an empty list")

            num_keys = len(y['spec']['kafka'].keys())
            if num_keys > 1:
                print(f"Received more keys than expected in spec.kafka, expected 1 - received {num_keys}")

        if "database" not in y['spec'].keys():
            print("spec.database is missing")
        else:
            if "type" not in y['spec']['database'].keys():
                print("spec.database.type is missing")

            if "ad_users" not in y['spec']['database'].keys():
                print("spec.database.ad_users is missing")
            else:
                if not isinstance(y['spec']['database']['ad_users'], list):
                    print("spec.database.ad_users is not a list")
                num_items = len(y['spec']['database']['ad_users'])
                if num_items == 0:
                    print("spec.database.ad_users is an empty list")

            if "scripts" not in y['spec']['database'].keys():
                print("spec.database.scripts is missing")
            else:
                if not isinstance(y['spec']['database']['scripts'], list):
                    print("spec.database.scripts is not a list")
                num_items = len(y['spec']['database']['scripts'])
                if num_items == 0:
                    print("spec.database.scripts is an empty list")
                for script in y['spec']['database']['scripts']:
                    if not isinstance(script, dict):
                        print("A script in spec.database.scripts is not parsed as a dict")
                    else:
                        if "name" not in script.keys():
                            print("script.name is missing from a script in spec.database.scripts")
                        if "entrypoint" not in script.keys():
                            if "name" not in script.keys() or not isinstance(script['name'], str):
                                print("script.entrypoint is missing from a script in spec.database.scripts")
                            else:
                                print(f"script.entrypoint is missing from script {script['name']} "
                                      f"in spec.database.scripts")
                        if "schedule" not in script.keys():
                            if "name" not in script.keys() or not isinstance(script['name'], str):
                                print("script.schedule is missing from a script in spec.database.scripts")
                            else:
                                print(f"script.schedule is missing from script {script['name']} "
                                      f"in spec.database.scripts")
                        else:
                            num_keys = len(script['schedule'].keys())
                            if num_keys != 1:
                                if "name" not in script.keys() or not isinstance(script['name'], str):
                                    print(
                                        f"script.schedule should have 1 key for a script in spec.database.scripts, found {str(num_keys)} keys")
                                else:
                                    print(f"script.schedule should have 1 key for script {script['name']} "
                                          f"in spec.database.scripts, found {str(num_keys)} keys")
                            else:
                                key = list(script['schedule'].keys())[0]
                                if key != "cron" and key != "priority":
                                    if "name" not in script.keys() or not isinstance(script['name'], str):
                                        print("Invalid key for script.schedule for a script in spec.database.scripts - "
                                              f"Expected one of 'cron' 'priority', recevied: {key}")
                                    else:
                                        print(f"Invalid key for script.schedule for script {script['name']} in "
                                              f"spec.database.scripts - Expected one of 'cron' 'priority', recevied:"
                                              f" {key}")


if __name__ == '__main__':
    fp = sys.argv[1]
    print("Potential errors detected:")
    print_potential_problems(fp)
    print()
    print("Your input as json: ")
    print()
    print_file_as_json(fp)
