import os
import trino
import pandas as pd
import caval


def get_env_var(var_name, default=None):
    return os.environ.get(var_name, default)

def prepare_query(cols):
  query = """
  SELECT
  concat(policy_nr, '|', policy_version_modul_sqn, '|', stednr, '|', product_code, '|', product_sequence, '|', object_nr, '|', coverage_nr) AS ORDERID,
  premium_txtypecode AS LINENUMBER,
  premium_txmetasourceeventtime AS SUBLINENUMBER,
  'SC-NO-001-001' AS EVENTTYPEID,
  """ + cols + """
  FROM commission.int_sales_commission_obt
  WHERE
  policy_startdate >= '2024-07-01'
  AND product_code <> '599'
  AND NOT coverage_nr IN ('020002', '518560', 'BILSAVN', 'AVBRUDD')
  AND NOT policy_nr IN ('3023044', '3518094', '3134218', '3101623', '3135769', '3137909')
  AND product_tilgangskode IN ('2', '6')
  AND (product_agentnr1 in (""" + caval.CAVAL_AGENTS + """) or product_agentnr2 in (""" + caval.CAVAL_AGENTS + """))
  """
  return query

def fetch_and_save(conn, query, output_filename):
  cur = conn.cursor()
  cur.execute(query)
  rows = cur.fetchall()

  df = pd.DataFrame(rows, columns=[desc[0] for desc in cur.description])
  df.to_csv(output_filename, index=False, sep=';')

  print("Data has been successfully saved to " + output_filename)

def main():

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

  query = prepare_query(caval.TXSTA_COLS)
  fetch_and_save(conn, query, output_filename="transactions_txsta.csv")

  query = prepare_query(caval.TXTA_COLS)
  fetch_and_save(conn, query, output_filename="transactions_txta.csv")

if __name__ == "__main__":
  main()
