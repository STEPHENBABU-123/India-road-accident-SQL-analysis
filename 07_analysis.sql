-- A. Year analysis

-- Q1. Accidents, deaths, injuries by year
SELECT year, SUM(accidents) accidents, SUM(deaths) deaths, SUM(injuries) injuries
FROM fact_state GROUP BY year ORDER BY year;

-- Q2. Peak and lowest year (accidents)
SELECT TOP 1 year, SUM(accidents) accidents FROM fact_state GROUP BY year ORDER BY accidents DESC;
SELECT TOP 1 year, SUM(accidents) accidents FROM fact_state GROUP BY year ORDER BY accidents ASC;

-- Q3. YoY % change
WITH y AS (SELECT year, SUM(accidents) acc FROM fact_state GROUP BY year)
SELECT year, acc,
       LAG(acc) OVER (ORDER BY year) AS prev_acc,
       CAST(100.0*(acc - LAG(acc) OVER (ORDER BY year))/NULLIF(LAG(acc) OVER (ORDER BY year),0) AS DECIMAL(6,2)) AS yoy_pct
FROM y ORDER BY year;

-- Q4. COVID impact (2020 vs 2019) and recovery (2023 vs 2019)
WITH y AS (SELECT year, SUM(accidents) acc FROM fact_state GROUP BY year)
SELECT CAST(100.0*(a20.acc-a19.acc)/a19.acc AS DECIMAL(6,2)) AS covid_impact_pct,
       CAST(100.0*a23.acc/a19.acc AS DECIMAL(6,2)) AS recovery_pct
FROM y a19, y a20, y a23
WHERE a19.year=2019 AND a20.year=2020 AND a23.year=2023;

-- Q5. CAGR 2001-2023
WITH y AS (SELECT year, SUM(accidents) acc FROM fact_state GROUP BY year)
SELECT CAST((POWER(1.0*b.acc/a.acc, 1.0/22) - 1)*100 AS DECIMAL(6,2)) AS cagr_pct
FROM y a, y b WHERE a.year=2001 AND b.year=2023;

-- Q6. 3-year moving average and running total of deaths
WITH y AS (SELECT year, SUM(accidents) acc, SUM(deaths) dth FROM fact_state GROUP BY year)
SELECT year, acc,
       AVG(1.0*acc) OVER (ORDER BY year ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS ma3,
       SUM(dth) OVER (ORDER BY year ROWS UNBOUNDED PRECEDING) AS cumulative_deaths
FROM y ORDER BY year;


-- B. State and region

-- Q7. Top 10 states by accidents
SELECT TOP 10 s.state_name, SUM(f.accidents) accidents, SUM(f.deaths) deaths
FROM fact_state f JOIN dim_state s ON s.state_key = f.state_key
GROUP BY s.state_name ORDER BY accidents DESC;

-- Q8. Fatality rate by state with rank
SELECT s.state_name, s.region,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate,
       RANK() OVER (ORDER BY 1.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) DESC) AS severity_rank
FROM fact_state f JOIN dim_state s ON s.state_key = f.state_key
GROUP BY s.state_name, s.region;

-- Q9. Region comparison
SELECT s.region, SUM(f.accidents) accidents, SUM(f.deaths) deaths,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_state f JOIN dim_state s ON s.state_key = f.state_key
GROUP BY s.region ORDER BY deaths DESC;

-- Q10. Top 3 states per year (window + CTE)
WITH r AS (
  SELECT f.year, s.state_name, f.accidents,
         DENSE_RANK() OVER (PARTITION BY f.year ORDER BY f.accidents DESC) rk
  FROM fact_state f JOIN dim_state s ON s.state_key = f.state_key)
SELECT * FROM r WHERE rk <= 3 ORDER BY year, rk;

-- Q11. States above the overall fatality rate
WITH st AS (
  SELECT s.state_name, 100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) fr
  FROM fact_state f JOIN dim_state s ON s.state_key=f.state_key GROUP BY s.state_name),
tot AS (SELECT 100.0*SUM(deaths)/NULLIF(SUM(accidents),0) fr_all FROM fact_state)
SELECT st.state_name, CAST(st.fr AS DECIMAL(6,2)) fatality_rate
FROM st, tot WHERE st.fr > tot.fr_all ORDER BY st.fr DESC;

-- Q12. State change in deaths 2019 -> 2023 and contribution
WITH a AS (SELECT state_key, SUM(deaths) d FROM fact_state WHERE year=2019 GROUP BY state_key),
     b AS (SELECT state_key, SUM(deaths) d FROM fact_state WHERE year=2023 GROUP BY state_key)
SELECT s.state_name, a.d AS deaths_2019, b.d AS deaths_2023, b.d - a.d AS change,
       CAST(100.0*(b.d-a.d)/NULLIF(SUM(b.d-a.d) OVER (),0) AS DECIMAL(8,2)) AS contribution_pct
FROM a JOIN b ON a.state_key=b.state_key JOIN dim_state s ON s.state_key=a.state_key
ORDER BY change DESC;


-- C. Cause, vehicle, road, time

-- Q13. Cause ranking with share and fatality rate
SELECT c.cause_name, c.cause_category,
       SUM(f.accidents) accidents, SUM(f.deaths) deaths,
       CAST(100.0*SUM(f.accidents)/SUM(SUM(f.accidents)) OVER () AS DECIMAL(6,2)) AS share_pct,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_cause f JOIN dim_cause c ON c.cause_key=f.cause_key
GROUP BY c.cause_name, c.cause_category ORDER BY accidents DESC;

-- Q14. Driver-behaviour share of accidents
SELECT CAST(100.0*SUM(CASE WHEN c.cause_category='Driver Behaviour' THEN f.accidents END)
            /SUM(f.accidents) AS DECIMAL(6,2)) AS driver_behaviour_pct
FROM fact_cause f JOIN dim_cause c ON c.cause_key=f.cause_key;

-- Q15. Vehicle deaths and fatality rate
SELECT v.vehicle_type, SUM(f.accidents) accidents, SUM(f.deaths) deaths,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_vehicle f JOIN dim_vehicle v ON v.vehicle_key=f.vehicle_key
GROUP BY v.vehicle_type ORDER BY deaths DESC;

-- Q16. Vulnerable road user death share
SELECT CAST(100.0*SUM(CASE WHEN v.is_vulnerable=1 THEN f.deaths END)/SUM(f.deaths) AS DECIMAL(6,2)) AS vulnerable_death_pct
FROM fact_vehicle f JOIN dim_vehicle v ON v.vehicle_key=f.vehicle_key;

-- Q17. Road type share and fatality rate
SELECT r.road_type, r.road_group, SUM(f.accidents) accidents, SUM(f.deaths) deaths,
       CAST(100.0*SUM(f.accidents)/SUM(SUM(f.accidents)) OVER () AS DECIMAL(6,2)) AS share_pct,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_road f JOIN dim_road_type r ON r.road_type_key=f.road_type_key
GROUP BY r.road_type, r.road_group ORDER BY accidents DESC;

-- Q18. Time slot: accidents, deaths, fatality rate
SELECT t.time_slot, SUM(f.accidents) accidents, SUM(f.deaths) deaths,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_time f JOIN dim_time_slot t ON t.time_slot_key=f.time_slot_key
GROUP BY t.time_slot, t.slot_order ORDER BY t.slot_order;

-- Q19. Night vs day
SELECT CASE WHEN t.is_night=1 THEN 'Night' ELSE 'Day' END AS period,
       SUM(f.accidents) accidents,
       CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) AS fatality_rate
FROM fact_time f JOIN dim_time_slot t ON t.time_slot_key=f.time_slot_key
GROUP BY CASE WHEN t.is_night=1 THEN 'Night' ELSE 'Day' END;


-- D. Descriptive and diagnostic

-- Q20. Descriptive statistics per state-year
SELECT COUNT(accidents) n, AVG(1.0*accidents) mean_acc, MIN(accidents) min_acc, MAX(accidents) max_acc,
       STDEV(accidents) std_acc
FROM fact_state;

-- Q21. Median accidents per state-year
SELECT DISTINCT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY accidents) OVER () AS median_acc FROM fact_state;

-- Q22. Outliers: state-years more than 3 standard deviations from mean
WITH s AS (SELECT AVG(1.0*accidents) m, STDEV(accidents) sd FROM fact_state)
SELECT f.year, f.state_key, f.accidents
FROM fact_state f, s WHERE ABS(f.accidents - s.m) > 3*s.sd;

-- Q23. Fatality category count per state-year
SELECT fatality_category, COUNT(*) n FROM fact_state GROUP BY fatality_category;

-- Q24. Data quality: how far are stored rates from recomputed rates?
SELECT AVG(ABS(stored_fatality_rate - fatality_rate_calc)) AS avg_diff_pp
FROM fact_state WHERE stored_fatality_rate IS NOT NULL AND fatality_rate_calc IS NOT NULL;