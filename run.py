"""Builds training.db from the raw CSV files, runs every SQL step and prints the results."""
import csv, pathlib, sqlite3

root = pathlib.Path(__file__).parent
path = root / "training.db"
path.unlink(missing_ok=True)
db = sqlite3.connect(path)
db.execute("PRAGMA foreign_keys = ON")
sql = lambda name: (root / "sql" / name).read_text(encoding="utf-8")

db.executescript(sql("01_schema.sql"))
for table in ("trainees", "programs", "registrations"):
    with open(root / f"data/raw/{table}.csv", encoding="utf-8", newline="") as f:
        header, *rows = csv.reader(f)
    db.executemany(f"INSERT INTO raw_{table} VALUES ({','.join('?' * len(header))})", rows)

def show(name):
    for query in sql(name).split(";"):
        if "SELECT" in query:
            print([ln for ln in query.strip().splitlines() if ln.startswith("--")][-1])
            cur = db.execute(query)
            for row in cur:
                print("  ", *row, sep=" | ")

show("02_quality_checks.sql")
db.executescript(sql("03_cleaning.sql"))
show("04_analysis.sql")

for table in ("programs", "trainees", "registrations", "rejected_registrations"):
    cur = db.execute(f"SELECT * FROM {table} ORDER BY 1")
    with open(root / f"data/clean/{table}.csv", "w", encoding="utf-8", newline="") as f:
        out = csv.writer(f)
        out.writerow(c[0] for c in cur.description)
        rows = cur.fetchall()
        out.writerows(rows)
    print(table, len(rows))
db.commit()
