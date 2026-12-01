USE flight_project;

DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS airlines;
DROP TABLE IF EXISTS airports;

CREATE TABLE airports (
    airport_id INT PRIMARY KEY,
    airport_code VARCHAR(3) NOT NULL,
    airport_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state CHAR(2) NOT NULL
) 
ENGINE=InnoDB;

CREATE TABLE airlines (
    carrier_code VARCHAR(20) PRIMARY KEY,
    airline_name VARCHAR(100) NOT NULL
) 
ENGINE=InnoDB;

CREATE TABLE flights (
    flight_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    flight_date DATE NOT NULL,
    carrier_code VARCHAR(20) NOT NULL,
    origin_airport_id INT NOT NULL,
    dest_airport_id INT NOT NULL,
    dep_delay DECIMAL(10,2),
    arr_delay DECIMAL(10,2),
    cancelled TINYINT NOT NULL,
    cancellation_code VARCHAR(1),

    CONSTRAINT fk_flights_airline
        FOREIGN KEY (carrier_code)
        REFERENCES airlines (carrier_code),

    CONSTRAINT fk_flights_origin
        FOREIGN KEY (origin_airport_id)
        REFERENCES airports (airport_id),

    CONSTRAINT fk_flights_destination
        FOREIGN KEY (dest_airport_id)
        REFERENCES airports (airport_id),

    CONSTRAINT chk_flights_cancelled
        CHECK (cancelled IN (0, 1))
) 
ENGINE=InnoDB;

-- Populate Airports
INSERT INTO airports (
    airport_id,
    airport_code,
    airport_name,
    city,
    state
)

SELECT
    CAST(a.airport_id AS UNSIGNED),
    a.airport_code,
    l.description,
    a.city,
    a.state

FROM (
    SELECT
        ORIGIN_AIRPORT_ID AS airport_id,
        ORIGIN AS airport_code,
        ORIGIN_CITY_NAME AS city,
        ORIGIN_STATE_ABR AS state
    FROM staging_flights

    UNION

    SELECT
        DEST_AIRPORT_ID AS airport_id,
        DEST AS airport_code,
        DEST_CITY_NAME AS city,
        DEST_STATE_ABR AS state
    FROM staging_flights
) AS a

JOIN l_airport_id AS l
    ON a.airport_id = l.code;

-- Populate Airlines
INSERT INTO airlines (
    carrier_code,
    airline_name
)
SELECT DISTINCT
    f.OP_UNIQUE_CARRIER,
    l.description

FROM staging_flights AS f

JOIN l_unique_carriers AS l
    ON f.OP_UNIQUE_CARRIER = l.code;

-- Populate Flights
INSERT INTO flights (
    flight_date,
    carrier_code,
    origin_airport_id,
    dest_airport_id,
    dep_delay,
    arr_delay,
    cancelled,
    cancellation_code
)
SELECT
    STR_TO_DATE(
        SUBSTRING_INDEX(FL_DATE, ' ', 1),
        '%c/%e/%Y'
    ),

    OP_UNIQUE_CARRIER,
    CAST(ORIGIN_AIRPORT_ID AS UNSIGNED),
    CAST(DEST_AIRPORT_ID AS UNSIGNED),
    CAST(NULLIF(DEP_DELAY, '') AS DECIMAL(10,2)),
    CAST(NULLIF(ARR_DELAY, '') AS DECIMAL(10,2)),
    CAST(NULLIF(CANCELLED, '') AS DECIMAL(10,2)),
    NULLIF(CANCELLATION_CODE, '')

FROM staging_flights;