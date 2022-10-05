import logging
import os

import pyodbc

def run_query(query):
    logging.basicConfig(
        format='%(asctime)s %(levelname)-8s %(message)s',
        level=logging.INFO,
        datefmt='%Y-%m-%d %H:%M:%S')
    logger = logging.getLogger()
    logger.setLevel(logging.INFO)

    database = os.getenv("db_name")
    server = os.getenv("db_server")
    username = os.getenv("scoped_db_user")
    password = os.getenv("scoped_db_pass")

    creds = {
        "db_name": database,
        "db_server": server,
        "scoped_db_user": username,
        "scoped_db_pass": password
    }

    for name, cred in creds.items():
        if cred is None or cred == "":
            logger.warning(f"Credential {name} is None or empty")

    connectionString = (('DRIVER={ODBC Driver 17 for SQL Server};SERVER=' + server +
                         ';DATABASE=' + database + ';UID=' + username + ';PWD={' + password + "}"))

    conn = pyodbc.connect(connectionString, timeout=25, autocommit=True)

    logger.info("running query:")
    logger.info(query)

    cursor = conn.cursor()
    cursor.execute(query)
    cursor.commit()
    cursor.close()
    conn.close()
    logger.info("Done")
