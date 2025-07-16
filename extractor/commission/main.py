import os
from datetime import datetime
import requests
import json
import trino
import pandas as pd
import paramiko
import argparse


def get_args():
  parser = argparse.ArgumentParser(description="extract data")
  parser.add_argument(
      "--sftp_env", type=str, help="sftp environment"
  )
  args = parser.parse_args()
  return args


def get_env_var(var_name, default=None):
  return os.environ.get(var_name, default)


def fetch_and_save(conn, query, csv_filename):
  cur = conn.cursor()
  cur.execute(query)
  rows = cur.fetchall()

  df = pd.DataFrame(rows, columns=[desc[0] for desc in cur.description])
  df.to_csv(csv_filename, index=False, sep='|')

  print("Data has been successfully saved to " + csv_filename)


def upload_to_sftp(csv_filename, sftp_remote_file, sftp_host, sftp_port, sftp_user, sftp_password):
  transport = None
  sftp = None
  try:
    transport = paramiko.Transport((sftp_host, sftp_port))
    transport.connect(username=sftp_user, password=sftp_password)
    sftp = paramiko.SFTPClient.from_transport(transport)
    sftp.put(csv_filename, sftp_remote_file)
    message = "Data has been successfully uploaded to " + sftp_remote_file
    print(message)
  except Exception as e:
    print(f"Failed to upload file: {e}")
    raise
  finally:
    if sftp is not None:
      sftp.close()
    if transport is not None:
      transport.close()
  return message


def notify(webhook_url, message):
  headers = {
    "Content-Type": "application/json"
  }
  payload = {
    "text": message
  }
  try:
    response = requests.post(webhook_url, headers=headers, data=json.dumps(payload))
    if response.status_code == 200:
      print("Message sent successfully")
    else:
      print(f"Failed to send message: {response.status_code}, {response.text}")
  except Exception as e:
    print(f"An error occurred: {e}")
    raise


def export_data_to_sftp(dataset, conn, csv_filename, sftp_path, sftp_host, sftp_port, sftp_user, sftp_password, webhook_url):
  try:
    query = f"SELECT * FROM {dataset}"
    sftp_remote_file = os.path.join(sftp_path, csv_filename)
    fetch_and_save(conn, query, csv_filename)
    message = upload_to_sftp(csv_filename, sftp_remote_file, sftp_host, sftp_port, sftp_user, sftp_password)
    notify(webhook_url, message)
  except Exception as e:
    message = f"An error occurred exporting data to internal sftp: {e}"
    print(message)
    notify(webhook_url, message)


def main():

  webhook_url = "https://tryg.webhook.office.com/webhookb2/0cab6f99-29d2-4d21-887e-d240cd7432d3@0fadfa8b-6e6e-44b1-a381-6203bfe1a199/IncomingWebhook/671ff129ea254d2ca40aeff481cbebc5/40740875-c40f-44c2-b65e-78838f579dff/V2I57qGMuh2wiOCa_vUpmKZvpgjswhiomTcO6KMwC8Yr01"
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

  sftp_host = get_env_var(f"sftp_internal_server_{args.sftp_env}")
  sftp_port = 22
  sftp_user = get_env_var(f"sftp_user_provision_nordic_{args.sftp_env}")
  sftp_password = get_env_var(f"sftp_password_provision_nordic_{args.sftp_env}")
  sftp_path = get_env_var(f"sftp_path_provision_nordic_{args.sftp_env}")
  sap_env = get_env_var(f"sap_pn_{args.sftp_env}")

  timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')

  if args.sftp_env == 'test':
    suffix = ""
  else:
    suffix = "_caval"
  export_data_to_sftp(f"commission.int_sales_commission_transactions{suffix}", conn, f"{sap_env}_TXSTA_TST_{timestamp}_SCNO001001.txt", sftp_path, sftp_host, sftp_port, sftp_user, sftp_password, webhook_url)
  export_data_to_sftp(f"commission.int_sales_commission_agent_mapping_transactions{suffix}", conn, f"{sap_env}_TXTA_TST_{timestamp}_SCNO001001.txt", sftp_path, sftp_host, sftp_port, sftp_user, sftp_password, webhook_url)
  export_data_to_sftp(f"commission.int_agentno_position_transactions{suffix}", conn, f"{sap_env}_OGPO_TST_{timestamp}_SCNO003004.txt", sftp_path, sftp_host, sftp_port, sftp_user, sftp_password, webhook_url)
  export_data_to_sftp(f"commission.int_agentno_participant_transactions{suffix}", conn, f"{sap_env}_OGPT_TST_{timestamp}_SCNO003001.txt", sftp_path, sftp_host, sftp_port, sftp_user, sftp_password, webhook_url)


if __name__ == "__main__":
  main()
