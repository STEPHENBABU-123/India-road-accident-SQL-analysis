ALTER TABLE fact_state ADD
    fatality_rate_calc AS CAST(100.0*deaths/NULLIF(accidents,0) AS DECIMAL(6,2)),
    injury_rate_calc   AS CAST(100.0*injuries/NULLIF(accidents,0) AS DECIMAL(6,2)),
    persons_affected   AS (deaths + injuries),
    is_valid_row       AS (CASE WHEN accidents > 0 AND deaths IS NOT NULL AND injuries IS NOT NULL
                                  AND deaths <= accidents THEN 1 ELSE 0 END);

ALTER TABLE fact_state ADD fatality_category AS
    CASE WHEN 100.0*deaths/NULLIF(accidents,0) IS NULL THEN NULL
         WHEN 100.0*deaths/NULLIF(accidents,0) < 12 THEN 'Low'
         WHEN 100.0*deaths/NULLIF(accidents,0) <= 16 THEN 'Medium'
         ELSE 'High' END;


ALTER TABLE fact_vehicle ADD
    fatality_rate_calc AS CAST(100.0*deaths/NULLIF(accidents,0) AS DECIMAL(6,2));
ALTER TABLE fact_time ADD
    fatality_rate_calc AS CAST(100.0*deaths/NULLIF(accidents,0) AS DECIMAL(6,2));
ALTER TABLE fact_road ADD
    fatality_rate_calc AS CAST(100.0*deaths/NULLIF(accidents,0) AS DECIMAL(6,2));


SELECT 'fact_state'   AS tbl, COUNT(*) AS rows_loaded, 574 AS expected FROM fact_state
UNION ALL SELECT 'fact_vehicle', COUNT(*), 206 FROM fact_vehicle
UNION ALL SELECT 'fact_time',    COUNT(*), 184 FROM fact_time
UNION ALL SELECT 'fact_road',    COUNT(*),  92 FROM fact_road;

-- Years should run 2001 to 2023 in every table
SELECT MIN(year), MAX(year) FROM fact_time;

-- Eyeball a few rows against your Excel sheet
SELECT TOP 10 * FROM fact_road ORDER BY year, road_type_key;
