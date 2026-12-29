CREATE TABLE fact_cause (
    year INT NOT NULL,
    cause_key INT NOT NULL REFERENCES dim_cause(cause_key),
    accidents INT NULL, deaths INT NULL, injuries INT NULL,
    stored_pct_of_total DECIMAL(6,2) NULL,
    PRIMARY KEY (year, cause_key)
);

INSERT INTO fact_cause (year, cause_key, accidents, deaths, injuries, stored_pct_of_total)
SELECT 2001 + (row_id-1)/11,          -- year
       ((row_id-1) % 11) + 1,         -- cause_key (1..11)
       Accidents, Deaths, Injuries, Pct_of_Total
FROM stg_cause;


select * from stg_cause

SELECT year, SUM(pct) FROM (SELECT year, SUM(stored_pct_of_total) pct FROM fact_cause GROUP BY year) x GROUP BY year;
SELECT COUNT(*) FROM fact_cause;   -- expect 253





/* ---------- fact_state ---------- */
CREATE TABLE fact_state (
    year                  INT NOT NULL,
    state_key             INT NOT NULL REFERENCES dim_state(state_key),
    accidents             INT NULL,
    deaths                INT NULL,
    injuries              INT NULL,
    stored_fatality_rate  DECIMAL(6,2) NULL,
    stored_injury_rate    DECIMAL(6,2) NULL,
    PRIMARY KEY (year, state_key)
);

INSERT INTO fact_state (year, state_key, accidents, deaths, injuries,
                        stored_fatality_rate, stored_injury_rate)
SELECT 2001 + (row_id - 1) % 23,        -- year: cycles 2001..2023 inside each state
       (row_id - 1) / 23 + 1,           -- state_key: changes every 23 rows
       TRY_CAST(Total_Accidents   AS INT),
       TRY_CAST(Total_Deaths      AS INT),
       TRY_CAST(Total_Injuries    AS INT),
       TRY_CAST(Fatality_Rate_Pct AS DECIMAL(6,2)),
       TRY_CAST(Injury_Rate_Pct   AS DECIMAL(6,2))
FROM stg_state;
GO

/* ---------- fact_vehicle ---------- */
CREATE TABLE fact_vehicle (
    year                 INT NOT NULL,
    vehicle_key          INT NOT NULL REFERENCES dim_vehicle(vehicle_key),
    accidents            INT NULL,
    deaths               INT NULL,
    stored_pct_of_total  DECIMAL(6,2) NULL,
    PRIMARY KEY (year, vehicle_key)
);

INSERT INTO fact_vehicle (year, vehicle_key, accidents, deaths, stored_pct_of_total)
SELECT 2001 + (row_id - 1) / 9,         -- year changes every 9 rows
       ((row_id - 1) % 9) + 1,          -- vehicle_key cycles 1..9
       TRY_CAST(Accidents_Involved AS INT),
       TRY_CAST(Deaths             AS INT),
       TRY_CAST(Pct_of_Total_Acc   AS DECIMAL(6,2))
FROM stg_vehicle;
GO

/* ---------- fact_time ---------- */
CREATE TABLE fact_time (
    year           INT NOT NULL,
    time_slot_key  INT NOT NULL REFERENCES dim_time_slot(time_slot_key),
    accidents      INT NULL,
    deaths         INT NULL,
    PRIMARY KEY (year, time_slot_key)
);

INSERT INTO fact_time (year, time_slot_key, accidents, deaths)
SELECT 2001 + (row_id - 1) / 8,         -- year changes every 8 rows
       ((row_id - 1) % 8) + 1,          -- time_slot_key cycles 1..8
       TRY_CAST(Accidents AS INT),
       TRY_CAST(Deaths    AS INT)
FROM stg_time;
GO

/* ---------- fact_road ---------- */
CREATE TABLE fact_road (
    year           INT NOT NULL,
    road_type_key  INT NOT NULL REFERENCES dim_road_type(road_type_key),
    accidents      INT NULL,
    deaths         INT NULL,
    PRIMARY KEY (year, road_type_key)
);

INSERT INTO fact_road (year, road_type_key, accidents, deaths)
SELECT 2001 + (row_id - 1) / 4,         -- year changes every 4 rows
       ((row_id - 1) % 4) + 1,          -- road_type_key cycles 1..4
       TRY_CAST(Accidents AS INT),
       TRY_CAST(Deaths    AS INT)
FROM stg_road;

