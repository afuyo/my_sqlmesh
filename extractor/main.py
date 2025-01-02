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
WHERE (
product_agentnr1 in (
40646,
40647,
40651,
40653,
40657,
40658,
40662,
40663,
40668,
40669,
40670,
40671,
40672,
40674,
40675,
40681,
40684,
40695,
40696,
40697,
40698,
40709,
40712,
40713,
40716,
40717,
40723,
40729,
40739,
40740,
40741,
40742,
40743,
40746,
40765,
40766,
40768,
40770,
40772,
40778,
40779,
40780,
40781,
40783,
40784,
40785,
40787,
40788,
40789,
40790,
40792,
40793,
40800,
40804,
40810,
40811,
40839,
40844,
40845
)
or product_agentnr2 in (
40646,
40647,
40651,
40653,
40657,
40658,
40662,
40663,
40668,
40669,
40670,
40671,
40672,
40674,
40675,
40681,
40684,
40695,
40696,
40697,
40698,
40709,
40712,
40713,
40716,
40717,
40723,
40729,
40739,
40740,
40741,
40742,
40743,
40746,
40765,
40766,
40768,
40770,
40772,
40778,
40779,
40780,
40781,
40783,
40784,
40785,
40787,
40788,
40789,
40790,
40792,
40793,
40800,
40804,
40810,
40811,
40839,
40844,
40845
)
)
"""

cur = conn.cursor()
cur.execute(query)
rows = cur.fetchall()

df = pd.DataFrame(rows, columns=[desc[0] for desc in cur.description])

df.to_csv('transactions.csv', index=False, sep=';')

print("Data has been successfully saved to transactions.csv")
