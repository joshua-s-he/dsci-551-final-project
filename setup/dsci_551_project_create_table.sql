SET GLOBAL local_infile = ON;
SHOW GLOBAL VARIABLES LIKE 'local_infile';

CREATE DATABASE IF NOT EXISTS flight_project;
USE flight_project;

DROP TABLE IF EXISTS staging_flights;
CREATE TABLE staging_flights (
    YEAR TEXT,
    FL_DATE TEXT,
    OP_UNIQUE_CARRIER TEXT,
    ORIGIN_AIRPORT_ID TEXT,
    ORIGIN TEXT,
    ORIGIN_CITY_NAME TEXT,
    ORIGIN_STATE_ABR TEXT,
    DEST_AIRPORT_ID TEXT,
    DEST TEXT,
    DEST_CITY_NAME TEXT,
    DEST_STATE_ABR TEXT,
    DEP_DELAY TEXT,
    TAXI_OUT TEXT,
    TAXI_IN TEXT,
    ARR_DELAY TEXT,
    CANCELLED TEXT,
    CANCELLATION_CODE TEXT,
    CARRIER_DELAY TEXT,
    WEATHER_DELAY TEXT,
    NAS_DELAY TEXT,
    SECURITY_DELAY TEXT,
    LATE_AIRCRAFT_DELAY TEXT
);

-- LOAD DATA LOCAL INFILE
-- '/Users/joshuahe/Documents/Grad_School/DSCI_551/Project/flights_csv/2026Q1_Flight_Data/T_ONTIME_REPORTING_202601.csv'
-- INTO TABLE staging_flights
-- CHARACTER SET utf8mb4
-- FIELDS TERMINATED BY ','
-- OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n'
-- IGNORE 1 LINES;

SELECT COUNT(*) FROM flight_project.staging_flights;

SELECT * FROM flight_project.staging_flights LIMIT 10;

USE flight_project;

SELECT
    MONTH(
        STR_TO_DATE(
            SUBSTRING_INDEX(FL_DATE, ' ', 1),
            '%c/%e/%Y'
        )
    ) AS month,
    COUNT(*) AS flight_count
FROM staging_flights
GROUP BY month
ORDER BY month;
