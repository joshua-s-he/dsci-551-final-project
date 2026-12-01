import mysql.connector
from getpass import getpass
from pathlib import Path

connection = mysql.connector.connect(
    host="localhost",
    port=3306,
    user=input("MySQL username: "),
    password=getpass("MySQL password: "),
    database="flight_project",
    allow_local_infile=True
)

cursor = connection.cursor()

folder = Path("flights_csv/2026Q1_Flight_Data")

try:
    cursor.execute("SELECT COUNT(*) FROM staging_flights")
    existing_rows = cursor.fetchone()[0]

    if existing_rows > 0:
        raise ValueError(
            f"Table already contains {existing_rows:,} rows. "
            "Import stopped to prevent duplicates."
        )

    for month in ["202601", "202602", "202603"]:
        file_path = folder / f"T_ONTIME_REPORTING_{month}.csv"

        sql = r"""
            LOAD DATA LOCAL INFILE %s
            INTO TABLE staging_flights
            CHARACTER SET utf8mb4
            FIELDS TERMINATED BY ','
            OPTIONALLY ENCLOSED BY '"'
            LINES TERMINATED BY '\r\n'
            IGNORE 1 LINES;
        """

        cursor.execute(sql, (str(file_path),))
        print(f"{month}: {cursor.rowcount:,} rows imported")

        cursor.execute("SHOW WARNINGS LIMIT 10")
        for warning in cursor.fetchall():
            print("Warning:", warning)

    connection.commit()
    print("All three months committed successfully.")

except Exception:
    connection.rollback()
    raise

finally:
    cursor.close()
    connection.close()