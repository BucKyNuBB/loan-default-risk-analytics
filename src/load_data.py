"""Build the DuckDB database from the raw Lending Club file.

Usage:
    python src/load_data.py           # load + clean
    python src/load_data.py --kpis    # also print the KPI tables from sql/03_kpis.sql
"""
import argparse
import time
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
RAW_PATH = ROOT / "data" / "raw" / "accepted_2007_to_2018Q4.csv.gz"
DB_PATH = ROOT / "data" / "processed" / "lending.duckdb"
SQL_DIR = ROOT / "sql"


def split_statements(sql_text: str) -> list[str]:
    """Drop comment lines, then split the file into single statements."""
    lines = [line for line in sql_text.splitlines() if not line.strip().startswith("--")]
    return [s.strip() for s in "\n".join(lines).split(";") if s.strip()]


def run_file(con: duckdb.DuckDBPyConnection, name: str, **params: str) -> None:
    sql_text = (SQL_DIR / name).read_text(encoding="utf-8")
    for key, value in params.items():
        sql_text = sql_text.replace("{" + key + "}", value)
    for statement in split_statements(sql_text):
        con.execute(statement)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--kpis", action="store_true", help="print the KPI tables")
    args = parser.parse_args()

    if not RAW_PATH.exists():
        raise SystemExit(f"Raw file not found: {RAW_PATH}\nSee data/README.md for download steps.")

    con = duckdb.connect(str(DB_PATH))
    start = time.time()
    run_file(con, "01_load.sql", RAW_PATH=RAW_PATH.as_posix())
    run_file(con, "02_clean.sql")
    raw_n = con.execute("SELECT COUNT(*) FROM loans_raw").fetchone()[0]
    clean_n = con.execute("SELECT COUNT(*) FROM loans").fetchone()[0]
    print(f"Loaded {raw_n:,} raw loans -> {clean_n:,} finished loans in {time.time() - start:.0f}s")
    print(f"Database: {DB_PATH}")

    if args.kpis:
        kpi_sql = (SQL_DIR / "03_kpis.sql").read_text(encoding="utf-8")
        for statement in split_statements(kpi_sql):
            print()
            print(con.execute(statement).df().to_string(index=False))

    con.close()


if __name__ == "__main__":
    main()
