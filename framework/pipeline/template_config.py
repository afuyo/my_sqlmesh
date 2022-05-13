import os
import sys
from typing import List

import yaml

from root_file import ROOT_DIR


# Does not support list patches
def render_bicomponent(b: dict, patches: List[dict]) -> dict:
    for patch in patches:
        current_b = b
        current_patch = patch
        current_k = list(patch)[0]
        while current_k in current_b and isinstance(current_b[current_k], dict):
            current_b = current_b[current_k]
            current_patch = current_patch[current_k]
            current_k = list(current_patch)[0]

        current_b[current_k] = current_patch[current_k] # in-place mutation
    return b


def process_file_at_path(path: str, image):
    with open(path, 'r') as f:
        bicomponent = yaml.safe_load(f)

    if bicomponent['kind'] != 'BIComponent':
        return  # not BIComponent

    # strategic merge patches (?)
    patches = [{
        "spec": {
            "project": {
                "imageForScripts": image
            }
        }
    }]

    templated = render_bicomponent(bicomponent, patches)
    manifest = yaml.safe_dump(templated, default_flow_style=False)
    with open(path, 'w') as f:
        f.write(manifest)


if __name__ == '__main__':
    app = sys.argv[1]
    app_standardized = app.lower().replace("-", "_")
    image = sys.argv[2]

    # Iterate over top level for $app/
    for _, _, filenames in os.walk(f"{ROOT_DIR}/{app}"):
        files = filenames
        for file in files:
            if file.endswith(".yaml"):
                process_file_at_path(f"{ROOT_DIR}/{app}/{file}", image)
        break
