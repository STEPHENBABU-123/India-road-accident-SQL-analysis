CREATE PROCEDURE usp_state_summary @from_year INT, @to_year INT
AS
BEGIN
    SELECT s.state_name, SUM(f.accidents) accidents, SUM(f.deaths) deaths,
           CAST(100.0*SUM(f.deaths)/NULLIF(SUM(f.accidents),0) AS DECIMAL(6,2)) fatality_rate
    FROM fact_state f JOIN dim_state s ON s.state_key=f.state_key
    WHERE f.year BETWEEN @from_year AND @to_year
    GROUP BY s.state_name ORDER BY deaths DESC;
END;
GO
EXEC usp_state_summary 2015, 2023;


USE RoadAccidentDB;
GO
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
ORDER BY TABLE_NAME;


SELECT COUNT(*) FROM dim_state;      -- expect 25
SELECT TOP 5 * FROM stg_state;       -- should include a row_id column
SELECT COUNT(*) FROM fact_state;     -- expect 574 after loading


USE RoadAccidentDB;
GO

