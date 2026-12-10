USE flight_project;

-- Create experimental index
CREATE INDEX idx_delay_report
ON flights (cancelled, dep_delay, origin_airport_id, carrier_code);
