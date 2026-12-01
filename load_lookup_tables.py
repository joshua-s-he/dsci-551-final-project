"""Load the four BTS lookup CSVs into flight_project without changing flight data."""

import csv
from getpass import getpass
import io
from pathlib import Path


LOOKUP_FOLDER = Path("flights_csv/lookup_tables")

# These fixed table names mirror the source filenames.
LOOKUPS = {
    "L_AIRPORT.csv": "l_airport",
    "L_AIRPORT_ID.csv": "l_airport_id",
    "L_AIRPORT_SEQ_ID.csv": "l_airport_seq_id",
    "L_UNIQUE_CARRIERS.csv": "l_unique_carriers",
}


def read_lookup(path):
    data = path.read_bytes()
    try:
        contents = data.decode("utf-8-sig")
    except UnicodeDecodeError:
        contents = data.decode("cp1252")

    reader = csv.DictReader(io.StringIO(contents, newline=""))
    if reader.fieldnames != ["Code", "Description"]:
        raise ValueError(f"Unexpected CSV columns in {path.name}")

    rows = []
    seen = set()
    for line, record in enumerate(reader, start=2):
        code, description = record["Code"], record["Description"]
        if (
            None in record
            or not code
            or description is None
            or len(code) > 16
            or len(description) > 255
            or code in seen
        ):
            raise ValueError(f"Invalid or duplicate record: {path.name}, line {line}")
        seen.add(code)
        rows.append((code, description))
    if not rows:
        raise ValueError(f"No lookup records in {path.name}")
    return rows


def main():
    import mysql.connector

    # Validate all four files before connecting or creating tables.
    datasets = {
        table: read_lookup(LOOKUP_FOLDER / filename)
        for filename, table in LOOKUPS.items()
    }

    connection = mysql.connector.connect(
        host="localhost",
        port=3306,
        user=input("MySQL username (same as your flight import): "),
        password=getpass("MySQL password: "),
        database="flight_project",
        charset="utf8mb4",
    )
    cursor = connection.cursor()

    try:
        # Create tables before inserting: MySQL CREATE TABLE commits implicitly.
        for table in datasets:
            cursor.execute(f"""
                CREATE TABLE IF NOT EXISTS `{table}` (
                    code VARCHAR(16) CHARACTER SET utf8mb4
                        COLLATE utf8mb4_bin PRIMARY KEY,
                    description VARCHAR(255) NOT NULL
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
            """)

        to_load = {}
        for table, rows in datasets.items():
            cursor.execute(f"SELECT code, description FROM `{table}`")
            existing_rows = cursor.fetchall()
            if existing_rows:
                if dict(existing_rows) != dict(rows):
                    raise ValueError(
                        f"{table} already contains different data. "
                        "Stopped without replacing it."
                    )
                print(f"{table}: already loaded ({len(rows):,} rows); skipped")
            else:
                to_load[table] = rows

        for table, rows in to_load.items():
            sql = f"INSERT INTO `{table}` (code, description) VALUES (%s, %s)"
            for start in range(0, len(rows), 1000):
                cursor.executemany(sql, rows[start:start + 1000])

            cursor.execute(f"SELECT code, description FROM `{table}`")
            if dict(cursor.fetchall()) != dict(rows):
                raise ValueError(f"Verification failed for {table}")
            print(f"{table}: {len(rows):,} rows inserted and verified")

        connection.commit()
        print("Lookup import complete. Changes committed.")
    except Exception:
        connection.rollback()
        raise
    finally:
        cursor.close()
        connection.close()


if __name__ == "__main__":
    main()
