import csv
import yaml
from pathlib import Path

PROJECT_PATH = Path(__file__).parent.parent.parent.parent
OBJECT_MAPPINGS_PATH = PROJECT_PATH / "scripts" / "codegen" / "dataObjectMappings"

print("prodject path", PROJECT_PATH)
# Specify the path to the CSV file


assert (PROJECT_PATH / "config.yaml").exists()

# csv_file_path = Path(OBJECT_MAPPINGS_PATH / "tosca_translations.csv")
csv_file_path = Path(OBJECT_MAPPINGS_PATH / "tosca_acord_mappings.csv")
# Read the CSV data from the file
with open(csv_file_path, "r", encoding="utf-8") as csv_file:
    reader = csv.DictReader(csv_file)
    data_rows = list(reader)

# Process the data to build the metadata structure
dataObjectMappings = []

# Group data by 'file_identifier' and 'trans_file_name' to create mappings
mapping_keys = set(
    (row["file_identifier"], row["trans_file_name"]) for row in data_rows
)

for file_identifier, trans_file_name in mapping_keys:
    mapping = {
        "name": f"{file_identifier}_to_{trans_file_name}",
        "sourceDataObjects": [
            {"dataObjectType": "dataObject", "name": file_identifier}
        ],
        "targetDataObject": {"name": trans_file_name},
        "dataItemMappings": [],
    }

    # Collect data item mappings for this mapping
    for row in data_rows:
        if (
            row["file_identifier"] == file_identifier
            and row["trans_file_name"] == trans_file_name
        ):
            dataItemMapping = {
                "sourceDataItems": [
                    {"dataItemType": "dataItem", "name": row["field_indentifier"]}
                ],
                "targetDataItem": {"name": row["trans_field_name"]},
            }
            mapping["dataItemMappings"].append(dataItemMapping)

    dataObjectMappings.append(mapping)

# Build the final metadata structure
metadata = {"dataObjectMappings": dataObjectMappings}

# Output to YAML file
# output_yaml = Path(PROJECT_PATH / "tosca_metadata2.yaml")
output_yaml = Path(PROJECT_PATH / "tosca_sales_productagreement.yaml")
# output_yaml = Path("tosca_sales_productagreement.yaml")
with open(output_yaml, "w") as yamlfile:
    yaml.dump(metadata, yamlfile, sort_keys=False, allow_unicode=True)

# Optionally, print the YAML to console
print(yaml.dump(metadata, sort_keys=False, allow_unicode=True))
