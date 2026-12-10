USE flight_project;

-- DROP INDEX idx_delay_report ON flight_project.flights;

EXPLAIN ANALYZE

SELECT 
    f.carrier_code,
    a.airline_name,
    ROUND(SUM(f.DEP_DELAY)/count(*),0) AS avg_min_dep_delayed

FROM flights as f

LEFT JOIN airlines as a
    ON f.carrier_code = a.carrier_code

WHERE f.CANCELLED = 0
AND f.DEP_DELAY >=15

GROUP BY f.carrier_code

HAVING COUNT(f.flight_id) >= 1000

ORDER BY avg_min_dep_delayed DESC;