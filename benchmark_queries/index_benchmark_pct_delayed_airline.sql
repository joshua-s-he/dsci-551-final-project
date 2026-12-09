USE flight_project;

-- DROP INDEX idx_delay_report ON flight_project.flights;

EXPLAIN ANALYZE

SELECT 
    f.carrier_code,
    a.airline_name,
    ROUND(AVG(f.dep_delay >= 15)*100,1) AS pct_dep_delayed

FROM flights as f

LEFT JOIN airlines as a
    ON f.carrier_code = a.carrier_code

WHERE f.cancelled = 0

GROUP BY f.carrier_code

HAVING COUNT(f.DEP_DELAY) >= 1000

ORDER BY pct_dep_delayed DESC;