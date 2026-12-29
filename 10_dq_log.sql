CREATE OR ALTER PROCEDURE usp_state_summary
    @from_year INT,
    @to_year   INT
AS
BEGIN
    SELECT s.state_name,
           SUM(f.accidents) AS accidents,
           SUM(f.deaths)    AS deaths,
           CAST(100.0 * SUM(f.deaths) / NULLIF(SUM(f.accidents), 0) AS DECIMAL(6,2)) AS fatality_rate
    FROM dbo.fact_state f
    JOIN dbo.dim_state  s ON s.state_key = f.state_key
    WHERE f.year BETWEEN @from_year AND @to_year
    GROUP BY s.state_name
    ORDER BY deaths DESC;
END;
GO

EXEC usp_state_summary @from_year = 2015, @to_year = 2023;