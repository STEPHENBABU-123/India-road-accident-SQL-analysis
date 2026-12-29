-- How many key values are present?
SELECT COUNT(*) AS total_rows,
       COUNT(State) AS state_filled,
       COUNT(Year)  AS year_filled,
       COUNT(Total_Deaths) AS deaths_filled
FROM stg_state;

-- Distinct values
SELECT DISTINCT State FROM stg_state WHERE State IS NOT NULL;
SELECT DISTINCT Cause FROM stg_cause WHERE Cause IS NOT NULL;

-- Do stored rates match deaths / accidents?
SELECT COUNT(*) AS comparable,
       SUM(CASE WHEN ABS(Fatality_Rate_Pct - 100.0*Total_Deaths/NULLIF(Total_Accidents,0)) < 0.02
                THEN 1 ELSE 0 END) AS matching
FROM stg_state
WHERE Fatality_Rate_Pct IS NOT NULL AND Total_Deaths IS NOT NULL;