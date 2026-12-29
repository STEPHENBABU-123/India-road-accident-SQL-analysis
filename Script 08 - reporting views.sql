CREATE VIEW vw_year_summary AS
SELECT year, SUM(accidents) accidents, SUM(deaths) deaths, SUM(injuries) injuries,
       CAST(100.0*SUM(deaths)/NULLIF(SUM(accidents),0) AS DECIMAL(6,2)) fatality_rate
FROM fact_state GROUP BY year;
GO
CREATE VIEW vw_state_year AS
SELECT f.year, s.state_name, s.region, f.accidents, f.deaths, f.injuries, f.fatality_rate_calc
FROM fact_state f JOIN dim_state s ON s.state_key=f.state_key;
GO
CREATE VIEW vw_cause_year AS
SELECT f.year, c.cause_name, c.cause_category, f.accidents, f.deaths, f.injuries,
       CAST(100.0*f.accidents/SUM(f.accidents) OVER (PARTITION BY f.year) AS DECIMAL(6,2)) AS share_of_year_pct
FROM fact_cause f JOIN dim_cause c ON c.cause_key=f.cause_key;
GO
-- build vw_vehicle_year, vw_time_year, vw_road_year the same way




/* ---------- vw_vehicle_year ---------- */
CREATE VIEW vw_vehicle_year AS
SELECT f.year,
       v.vehicle_type,
       v.vehicle_group,
       v.is_vulnerable,
       f.accidents,
       f.deaths,
       f.fatality_rate_calc,
       CAST(100.0 * f.accidents
            / NULLIF(SUM(f.accidents) OVER (PARTITION BY f.year), 0)
            AS DECIMAL(6,2)) AS share_of_year_pct
FROM fact_vehicle f
JOIN dim_vehicle  v ON v.vehicle_key = f.vehicle_key;
GO

/* ---------- vw_time_year ---------- */
CREATE VIEW vw_time_year AS
SELECT f.year,
       t.time_slot,
       t.slot_order,
       t.is_night,
       CASE WHEN t.is_night = 1 THEN 'Night' ELSE 'Day' END AS day_or_night,
       f.accidents,
       f.deaths,
       f.fatality_rate_calc,
       CAST(100.0 * f.accidents
            / NULLIF(SUM(f.accidents) OVER (PARTITION BY f.year), 0)
            AS DECIMAL(6,2)) AS share_of_year_pct
FROM fact_time f
JOIN dim_time_slot t ON t.time_slot_key = f.time_slot_key;
GO

/* ---------- vw_road_year ---------- */
CREATE VIEW vw_road_year AS
SELECT f.year,
       r.road_type,
       r.road_group,
       f.accidents,
       f.deaths,
       f.fatality_rate_calc,
       CAST(100.0 * f.accidents
            / NULLIF(SUM(f.accidents) OVER (PARTITION BY f.year), 0)
            AS DECIMAL(6,2)) AS share_of_year_pct
FROM fact_road f
JOIN dim_road_type r ON r.road_type_key = f.road_type_key;
GO