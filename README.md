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
| Airlines by average delay | Average minutes among departures delayed 15+ minutes (airlines with 1,000+ departures) |
 
## Project Structure
 
```
flights_csv/               Monthly flight data and lookup tables (CSV)
setup/                     Scripts that create and load the database
sql_queries/               The report queries used by the app
project_interface.py       Streamlit app
benchmark_queries/         Four EXPLAIN ANALYZE benchmark scripts
index_experiment_results/  Recorded execution plans
```
 
## Requirements
 
 Install the Python dependencies:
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

### 4. Create an index on flights (cancelled, dep_delay, origin_airport_id, carrier_code)

```bash
mysql -u YOUR_MYSQL_USERNAME -p < setup/create_index_cdo.sql
```
 
## Run the App
 
```bash
streamlit run project_interface.py
```
 
Enter your MySQL credentials in the sidebar, choose a report, sort order and number of results, then click **Run**.
 
## Index Experiment
 
 Drop the experimental indexes, and take 3 "before" measurements for each query
 ```bash
mysql -u YOUR_MYSQL_USERNAME -p flight_project -e "DROP INDEX idx_delay_report ON flights;"
```

Then add the index back on `flights (cancelled, dep_delay, origin_airport_id, carrier_code)` and take 3 "after" measurements for each query:
 
```bash
mysql -u YOUR_MYSQL_USERNAME -p < setup/create_index_cdo.sql
```
 
Run the following queries with and without the index to compare indexing plans.

`index_benchmark_pct_delayed_airport.sql` runs `EXPLAIN ANALYZE` on the airport percentage of total flights delayed query.

`index_benchmark_avg_mins_airport.sql` runs `EXPLAIN ANALYZE` on the airport avg mins delayed query.

`index_benchmark_pct_delayed_airline.sql` runs `EXPLAIN ANALYZE` on the airline percentage of total flights delayed query.

`index_benchmark_avg_mins_airline.sql` runs `EXPLAIN ANALYZE` on the airline avg mins delayed query.

## Results from Index Experiments

The experiment compared query execution before and after adding the composite index `idx_delay_report` on `flights (cancelled, dep_delay, origin_airport_id, carrier_code)`. Times are the outermost operator’s completion time from `EXPLAIN ANALYZE`.

| Query | Mean before (ms) | Mean after (ms) | Execution time change | Speedup |
|---|---:|---:|---|---:|
| Airports by percentage delayed | 1,467.33 | 1,300.67 | 11.4% lower | 1.13× |
| Airports by average delay | 675.00 | 356.00 | 47.3% lower | 1.90× |
| Airlines by percentage delayed | 1,240.67 | 1,230.33 | 0.8% lower | 1.01× |
| Airlines by average delay | 672.33 | 368.00 | 45.3% lower | 1.83× |


Times are arithmetic means of three recorded executions per query and condition, using the outermost operator's completion time from `EXPLAIN ANALYZE`. Speedup equals mean before time divided by mean after time; values above 1 indicate faster execution.

| Query | Access to `flights` before | Access to `flights` after |
|---|---|---|
| Airports by percentage delayed | Table scan | Covering index lookup on `cancelled = 0` |
| Airports by average delay | Table scan | Covering index range scan on `cancelled = 0` and `dep_delay >= 15` |
| Airlines by percentage delayed | Table scan | Covering index lookup on `cancelled = 0` |
| Airlines by average delay | Table scan | Covering index range scan on `cancelled = 0` and `dep_delay >= 15` |

The index benefited the airport queries because it contained all required columns from `flights`. The airport percentage query’s mean execution time decreased by 11.4%. The airport average-delay query also used the delay threshold to restrict the index range, reducing its mean execution time by 47.3%.

The airline percentage query used a covering index lookup because the revised index included `carrier_code`. However, it still processed approximately 1.62 million non-cancelled flights. Its mean execution time decreased by only 0.8%, which does not establish a meaningful performance improvement.

The airline average-delay query changed from a table scan to a covering index range scan. It read approximately 357,000 qualifying delayed flights, reducing its mean execution time by 45.3%.

All four queries retained nested-loop left joins, aggregation using a temporary table, and an explicit sort. The index improved access to flight data without eliminating these later operations.

[View the recorded execution plans](index_experiment_results/index_experiment_results.txt)
 
## Data Source
 
U.S. Bureau of Transportation Statistics ([BTS](https://www.transtats.bts.gov/Tables.asp?QO_VQ=EFD)) on-time reporting data and lookup tables.

## Versions tested
- Python 3.14
- MySQL 26.7.0