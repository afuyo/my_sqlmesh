import os
import pandas as pd
from pathlib import Path
from metadatautils.yamlmodelgen2 import generate_sql, get_parsed_yaml
from utils import get_args


def generate_model(row, metadata_path):
    integrated_model_directory = row["integrated_model_directory"]
    model_name = "int_" + row["model_name"]
    # start = row["start"] only used by incremental
    integrated_model_path = os.path.join(
        "sdp_sqlmesh", integrated_model_directory, model_name + ".py"
    )
    domain = row["domain"]
    yaml_path = os.path.join(metadata_path, row["yaml_path"])
    parsed_yaml = get_parsed_yaml(yaml_path)
    # sqlmesh_model = generate_sql(parsed_yaml, domain)
    before_decorator, after_decorator = generate_sql(parsed_yaml, domain)

    import_packages = """
from typing import Union
from sqlglot import exp
from sqlmesh.core.model import model
from sqlmesh.core.macros import MacroEvaluator
from metadatautils.modelmetadata2 import (
    get_select_columns,
    get_select_column_no_dts,
    generate_greatest_meta_load_dts,
    get_cte_query,
)
"""

    #    integrated_model_decorator_incremental = f"""
    # @model(name="{domain}.{model_name}",
    #    is_sql=True,
    #    depends_on=["{domain}.{model_name}"],
    #     kind=dict(
    #        name=ModelKindName.INCREMENTAL_BY_TIME_RANGE,
    #        time_column="meta_load_dts",
    #        batch_size=30,
    #    ),
    #    partitioned_by=["month(meta_load_dts)"],
    #    cron="@daily",
    #    start="{start}",
    #    )
    # """
    integrated_model_decorator_full = f"""
@model(name="{domain}.{model_name}", is_sql=True, kind="FULL")

"""

    integrated_model = f"""{import_packages}
{before_decorator}
{integrated_model_decorator_full}
{after_decorator}
"""

    with open(integrated_model_path, "w") as file:
        file.write(integrated_model)


def main():
    args = get_args()

    metadata_path = Path(
        os.path.join("sdp_sqlmesh/scripts/codegen/metadata", args.domain, "yaml")
    )
    csv_path = os.path.join(
        "sdp_sqlmesh/scripts/codegen/metadata", args.domain, "integrated_tables.csv"
    )
    df = pd.read_csv(csv_path)
    defaults = {"start": "2024-04-01"}
    df = df.fillna(defaults)

    # Loop over each row in the CSV file
    for _, row in df.iterrows():
        generate_model(row, metadata_path)


if __name__ == "__main__":
    main()
