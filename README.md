# U.S. Flight Delay Explorer
 
A MySQL database and Streamlit app that ranks U.S. airports and airlines by departure delay, using flight data from Q1 2026.
 
DSCI 551, Fall 2026. Team member: Joshua He
 
## Reports
 
Each report can be sorted ascending or descending.
 
| Report | What it measures |
| --- | --- |
| Airports by percentage delayed | Share of non-cancelled departures delayed 15+ minutes (airports with 1,000+ departures) |
| Airports by average delay | Average minutes among departures delayed 15+ minutes (airports with 1,000+ such delays) |
| Airlines by percentage delayed | Share of non-cancelled departures delayed 15+ minutes (airlines with 1,000+ departures) |
| Airlines by average delay | Average minutes among departures delayed 15+ minutes |
 
## Project Structure
 
```
flights_csv/               Monthly flight data and lookup tables (CSV)
setup/                     Scripts that create and load the database
sql_queries/               The report queries used by the app
project_interface.py       Streamlit app
index_benchmark_demo.sql   EXPLAIN ANALYZE example
```
 
## Requirements
 
- Python 3
- MySQL 8.0 running on `localhost:3306`
- A MySQL user that can create databases and enable `local_infile`
 
```bash
pip install streamlit mysql-connector-python
```
 
## Setup
 
Run all commands from the project folder, in this order.
 
### 1. Create the database and staging table
 
```bash
mysql -u YOUR_MYSQL_USERNAME -p < setup/dsci_551_project_create_table.sql
```
 
### 2. Load the CSV files
 
```bash
python setup/load_Q12026.py
python setup/load_lookup_tables.py
```
 
Each script asks for your MySQL username and password. The flight loader stops if the staging table already has rows. To reload, start again from step 1.
 
### 3. Build the relational tables
 
```bash
mysql -u YOUR_MYSQL_USERNAME -p < setup/create_relational_db.sql
```
 
This creates and fills `airports`, `airlines` and `flights`. Running it again rebuilds all three and removes any added indexes.
 
## Run the App
 
```bash
streamlit run project_interface.py
```
 
Enter your MySQL credentials in the sidebar, choose a report, sort order and number of results, then click **Run**.
 
## Index Experiment
 
Take your "before" measurements first, then add an index on `flights (cancelled, dep_delay, origin_airport_id)`:
 
```bash
mysql -u YOUR_MYSQL_USERNAME -p < setup/create_index_cdo.sql
```
 
The index can speed up the airport reports but slow the airline percentage report. To remove it:
 
```bash
mysql -u YOUR_MYSQL_USERNAME -p flight_project -e "DROP INDEX idx_delay_report ON flights;"
```
 
`index_benchmark_demo.sql` runs `EXPLAIN ANALYZE` on the airport percentage query. Run it with and without the index to compare plans.
 
## Data Source
 
U.S. Bureau of Transportation Statistics (BTS) on-time reporting data and lookup tables.