import re
from pathlib import Path

import mysql.connector
import streamlit as st

st.title("U.S. Flight Delay Explorer")

username = st.sidebar.text_input("MySQL username")
password = st.sidebar.text_input("MySQL password")
queries = {
    "Rank airports by percentage departure delay":
        "project_pct_delayed_",

    "Rank airports by average departure delay (mins)":
        "project_avg_mins_delayed_",

    "Rank airlines by percentage departure delay":
        "project_airlines_pct_delayed_",

    "Rank airlines by average departure delay (mins)":
        "project_airlines_avg_mins_delayed_"
}

asc_desc = {
    "Ascending":
        "asc",
    "Descending":
        "desc"
}

# button_1 = st.button('Airport')
# button_2 = st.button('Airline')

selection_1 = st.selectbox("Choose a Report", list(queries))
selection_2 = st.selectbox("Order By", list(asc_desc))
selection_3 = st.number_input("Number of Results to Show", min_value = 1, value=10)

filename = f"{queries[selection_1]}{asc_desc[selection_2]}.sql"

if st.button("Run"):
    connection = None
    cursor = None

    try:
        # Read the selected SQL file beside this Python script.
        sql_path = Path(__file__).parent / "sql_queries" / filename
        sql = sql_path.read_text(encoding="utf-8-sig")

        # Your files begin with USE flight_project;.
        # The connection below already selects that database.
        sql = re.sub(
            r"\A\s*USE\s+flight_project\s*;\s*",
            "",
            sql,
            count=1,
            flags=re.IGNORECASE
        )

        connection = mysql.connector.connect(
            host="localhost",
            port=3306,
            user=username.strip(),
            password=password,
            database="flight_project"
        )

        cursor = connection.cursor(dictionary=True)

        with st.spinner("Running query..."):
            cursor.execute(sql)
            results = cursor.fetchall()

        if results:
            st.dataframe(results[0:selection_3], hide_index=True)
        else:
            st.info("No results found.")

    except mysql.connector.Error as error:
        st.error(f"MySQL error: {error}")

    except FileNotFoundError as error:
        st.error(f"SQL file not found: {error.filename}")

    finally:
        if cursor is not None:
            cursor.close()

        if connection is not None:
            connection.close()