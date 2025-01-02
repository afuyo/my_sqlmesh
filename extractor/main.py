import os
import trino
import pandas as pd


def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)


conn = trino.dbapi.connect(
    host=get_env_var("TRINO_URL"),
    port="443",
    user=get_env_var("scoped_db_user"),
    catalog="w41",
    schema="information_schema",
    http_scheme="https",
    auth=trino.auth.BasicAuthentication(
        get_env_var("scoped_db_user"), get_env_var("scoped_db_pass")
    ),
)

query = """
SELECT
  *
FROM commission.int_sales_commission
"""

cur = conn.cursor()
cur.execute(query)
rows = cur.fetchall()

df = pd.DataFrame(rows, columns=[desc[0] for desc in cur.description])

df.to_csv('transactions.csv', index=False, sep=';')

print("Data has been successfully saved to output.csv")
