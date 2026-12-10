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
    ROUND(AVG(f.dep_delay), 0) AS avg_min_dep_delayed
    -- ROUND(SUM(f.ARR_DELAY)/count(*),0) AS avg_min_arr_delayed
FROM flights AS f

LEFT JOIN airports as a
    ON f.origin_airport_id = a.airport_id

-- LEFT JOIN l_airport_id AS destination_airport
--     ON f.DEST_AIRPORT_ID = destination_airport.code

-- LEFT JOIN airline
--     ON f.carrier_code = airline.carrier_code

WHERE f.cancelled = 0
AND f.dep_delay >= 15

GROUP BY a.airport_id

HAVING COUNT(f.flight_id) >= 1000

ORDER BY avg_min_dep_delayed DESC;

-- LIMIT 100;