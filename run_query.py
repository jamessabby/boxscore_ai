import sqlite3

DB_PATH = "boxscore_ai.db"

with open("queries.sql", "r") as f: # reads the statements from queries.sql
    sql = f.read()

with sqlite3.connect(DB_PATH) as conn:
    conn.row_factory = sqlite3.Row  # lets columns be accessed by names 
    cur = conn.cursor()
    # Split by semicolon to support multiple queries in one file
    statements = [s.strip() for s in sql.split(";") if s.strip()]
    for i, stmt in enumerate(statements, 1):
        print(f"\n--- Query {i} ---")
        cur.execute(stmt)   # cursor is necessary to execute each query
        rows = cur.fetchall()   # retrieves all the results
        for row in rows:
            print(dict(row))
