import yaml
import os
import sys

#Check for missing or misspelled subscirption yaml files. The files are listed in the Config.yaml file.

def read_yaml_and_check_directory(yaml_file, directory):
    with open(yaml_file, 'r') as file:
        yaml_content = yaml.safe_load(file)

    # Extract 'fromSubscription' elements and add '.yaml' suffix
    from_subscription = [item['name'] + '.yaml' for item in yaml_content['spec']['kafka']['topics']['fromSubscription']]


    # Read the content of the sdp directory
    try:
        directory_content = os.listdir(directory)
    except FileNotFoundError:
        return f"Directory '{directory}' not found."

    print("direcotry_content")
    print(directory_content)
    # Check for missing or misspelled files
    missing_or_misspelled = []
    for item in from_subscription:
        if item not in directory_content:
            missing_or_misspelled.append(item)

    return from_subscription, missing_or_misspelled


yaml_file = 'sdp/Config.yaml'
directory = 'sdp'
from_subscription, missing_or_misspelled = read_yaml_and_check_directory(yaml_file, directory)
print("missing_or_misspelled")
print(missing_or_misspelled)
print("from subscritption")
print(sorted(from_subscription))

