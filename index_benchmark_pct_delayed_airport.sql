USE flight_project;

-- DROP INDEX idx_delay_report ON flight_project.flights;

EXPLAIN ANALYZE

SELECT
    -- f.FL_DATE,
    -- a.airport_id,
    a.airport_code,
    a.airport_name,
    a.city,
    -- a.state,
    -- f.DEST,
    -- destination_airport.description AS destination_airport_name,
    -- airline.description AS airline_name,
    ROUND(AVG(f.DEP_DELAY >= 15)*100,1) AS pct_dep_delayed
    -- ROUND(AVG(f.ARR_DELAY >= 15)*100,1) AS pct_arr_delayed
FROM flights AS f

LEFT JOIN airports AS a
    ON f.origin_airport_id = a.airport_id

-- LEFT JOIN l_airport_id AS destination_airport
--     ON f.DEST_AIRPORT_ID = destination_airport.code

-- LEFT JOIN l_unique_carriers AS airline
--     ON f.OP_UNIQUE_CARRIER = airline.code

WHERE f.cancelled = 0
-- AND f.DEP_DELAY >=0

GROUP BY a.airport_id

HAVING COUNT(f.dep_delay) >= 1000

ORDER BY pct_dep_delayed DESC;

-- LIMIT 100;