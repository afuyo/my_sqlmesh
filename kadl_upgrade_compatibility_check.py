import os
import yaml
import trino
import argparse
import pandas as pd


def fetch_table_name(yaml_file_path):
    """
    Fetch table names for all underlying objects we use from kadl from 'name' field in the YAML file.

    Args:
        yaml_file_path (str): Path to the YAML file.

    Returns:
        output: comma seperated string with table names.
    """

    with open(yaml_file_path, "r") as file:
        data = yaml.safe_load(file)

    dataset_names = []
    for table in data:
        dataset_name = table.get("name")
        if dataset_name.startswith('"shared_source_layer"'):
            name = dataset_name.split('.')[2].replace('"', '')
            dataset_names.append("'" + name + "'")
    output = (",".join(dataset_names))
    return output


def prepare_query(kadl_version_old, kadl_version_new, table_names):
    query = f"""
        with cte as(
        select
            old.table_name as table_name_old,
            new.table_name as table_name_new,
            old.column_name as column_name_old,
            new.column_name as column_name_new,
            old.data_type as data_type_old,
            new.data_type as data_type_new,
        case
            when old.data_type <> new.data_type then 'yes'
            else 'no'
        end as diff_data_types,
        case
            when old.is_nullable <> new.is_nullable then 'yes'
            else 'no'
        end as diff_is_nullable,
        case
            when new.column_name is null then 'yes'
            else 'no'
        end as column_missing
        from shared_source_layer.information_schema.columns old
        left outer join shared_source_layer.information_schema.columns new
        on (old.table_catalog = new.table_catalog
        and old.table_name = new.table_name
        and old.column_name = new.column_name)
        where old.table_schema  = '{kadl_version_old}'
        and new.table_schema  = '{kadl_version_new}'
        and old.table_name in ({table_names})
        )
        select * from cte
        where diff_data_types = 'yes' or diff_is_nullable = 'yes' or column_missing = 'yes'
    """
    return query


def get_env_var(var_name, default=None):
  return os.environ.get(var_name, default)


def get_args():
  parser = argparse.ArgumentParser(description="extract data")
  parser.add_argument(
      "--kadl-version-old", type=str, help="kadl version old like t360_2509"
  )
  parser.add_argument(
      "--kadl-version-new", type=str, help="kadl version old like t360_2519"
  )
  args = parser.parse_args()
  return args


def main():
    args = get_args()
    conn = trino.dbapi.connect(
        host=get_env_var("TRINO_URL"),
        port="443",
        user=get_env_var("scoped_db_user"),
        catalog=get_env_var("catalog"),
        schema="information_schema",
        http_scheme="https",
        auth=trino.auth.BasicAuthentication(
            get_env_var("scoped_db_user"), get_env_var("scoped_db_pass")
        ),
    )
    table_names = fetch_table_name('sdp_sqlmesh/external_models.yaml')
    query = prepare_query(args.kadl_version_old, args.kadl_version_new, table_names)

    cur = conn.cursor()
    cur.execute(query)
    rows = cur.fetchall()

    if rows:
        print("The following changes were detected in the schema:")
        df = pd.DataFrame(rows, columns=[desc[0] for desc in cur.description])
        print(df.to_string(index=False))
    else:
        print("No schema changes detected.")
    cur.close()


if __name__ == "__main__":
  main()
