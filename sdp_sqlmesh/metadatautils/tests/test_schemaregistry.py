import unittest
from metadatautils.schemaregistry import avro_to_trino_yaml
import json
from pathlib import Path

PROJECT_PATH = Path(__file__).parent.parent.parent.resolve()
TESTS_PATH = PROJECT_PATH / "metadatautils" / "tests"
assert (PROJECT_PATH / "config.yaml").exists()


class TestJsonToCustomYaml(unittest.TestCase):
    def setUp(self):
        # Load test data from the main JSON file
        with open(TESTS_PATH / "test_schemaregistry_data.json", "r") as file:
            test_data = json.load(file)

        self.tosca_topic1 = test_data["tosca_topic1"]
        tosca_json_schema_path = TESTS_PATH / "schemas" / test_data["tosca_json_data1"]
        # Load tosca_json_data from the separate JSON file
        with tosca_json_schema_path.open("r") as file:
            self.tosca_json_data1 = json.load(file)

        # Load gwaff_json_data from the separate JSON file
        self.gwaff_topic1 = test_data["gwaff_topic1"]
        gwaff_json_schema_path = TESTS_PATH / "schemas" / test_data["gwaff_json_data1"]

        with gwaff_json_schema_path.open("r") as file:
            self.gwaff_json_data1 = json.load(file)

    #  gwaff_topic1 = "raw.mokosh.ui-guidewire-cda-deduplicated-topics-affinity-pc-pc_policyperiod"

    # Flat schema with a decimal type
    # self.gwaff_json_data1 =  gwaff_json_data1
    def test_tosca_fields(self):
        result = avro_to_trino_yaml(self.tosca_json_data1, self.tosca_topic1)
        # Verify topic name and that there are two records: "data" and "headers"
        self.assertEqual(result["name"], self.tosca_topic1)
        self.assertEqual(len(result["records"]), 2)

        # Check the "data" record
        data_record = next(r for r in result["records"] if r["record"] == "data")
        self.assertIn("AB", data_record["columns"])
        self.assertIn("AC", data_record["columns"])
        self.assertEqual(data_record["columns"]["AB"], "VARCHAR")

        # Check the "headers" record
        headers_record = next(r for r in result["records"] if r["record"] == "headers")
        self.assertIn("operation", headers_record["columns"])
        self.assertEqual(headers_record["columns"]["operation"], "VARCHAR")

    def test_gwaff_fields(self):
        result = avro_to_trino_yaml(self.gwaff_json_data1, self.gwaff_topic1)
        # Verify topic name and that there is one "root" record
        self.assertEqual(result["name"], self.gwaff_topic1)
        self.assertEqual(len(result["records"]), 1)
        self.assertEqual(result["records"][0]["record"], "root")

        columns = result["records"][0]["columns"]
        self.assertIn("id", columns)
        self.assertIn("depositoverridepct", columns)
        self.assertEqual(columns["id"], "BIGINT")
        # depositoverridepct should be translated to a decimal type using the lambda.
        self.assertEqual(columns["depositoverridepct"], "DECIMAL(38, 3)")


if __name__ == "__main__":
    unittest.main()
