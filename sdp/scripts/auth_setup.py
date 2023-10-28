from py_db_query import run_query

query = f"""
    GRANT CONTROL TO "me.myself@tryg.no";
"""
run_query(query)
