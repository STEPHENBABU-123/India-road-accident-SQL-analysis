# India Road Accident Analysis (2001–2023): SQL Server Project

A SQL Server project that loads, checks, cleans and models 23 years of India road accident data, then answers 24 business questions with SQL queries.

**Tools:** SQL Server, SQL Server Management Studio (SSMS)
**Author:** [Your Name] | **LinkedIn:** [Your LinkedIn URL]

---

## 1. Business problem

Road safety officers and transport planners need one trusted place to see:

- How have accidents, deaths and injuries changed from 2001 to 2023?
- Which states, vehicle types, road types and times of day are the most dangerous?
- What are the main causes of accidents?
- How did the 2020 (COVID-19) period affect the numbers?

This project builds the database and the queries that answer those questions.

---

## 2. Dataset

The Excel workbook has **5 sheets**, each covering 2001–2023.

| Sheet | What it shows | One row is |
|-------|---------------|------------|
| `india_accidents_statewise` | Accidents, deaths, injuries for 25 states | 1 state in 1 year |
| `india_accidents_causewise` | 11 causes, such as over speeding and drunken driving | 1 cause in 1 year |
| `india_accidents_vehiclewise` | 9 vehicle types, such as two wheelers and pedestrians | 1 vehicle type in 1 year |
| `india_accidents_timewise` | 8 time slots of 3 hours each | 1 time slot in 1 year |
| `india_accidents_roadtype` | National Highways, State Highways, Other Roads, City Roads | 1 road type in 1 year |

Only **Year** is common to all five sheets, so they cannot be joined to each other except through Year.

### Data quality note

The source file had Excel's *Remove Duplicates* applied column by column. As a result:

- Key columns (Year, State, Cause, Vehicle_Type, Time_Slot, Road_Type) are mostly blank.
- The stored fatality rate matches deaths ÷ accidents on only about 3% of rows.
- Percentage-of-total columns do not add up to 100 for most years.
- Some numeric cells are blank.

**How I handled it:**

1. Kept the raw data untouched in staging tables (`stg_*`).
2. Checked and recorded every problem in a `dq_log` table.
3. Rebuilt the key columns from row order for practice. This is not reliable for real reporting.
4. Recalculated all rates from the counts instead of using the stored rates.

> **Important:** This is a learning project on a sample file. The results should not be quoted as official statistics.

---

## 3. Database design

The design is a **star schema**: raw staging tables, small descriptive (dimension) tables, and number (fact) tables.

```
Staging (raw copy)      Dimensions (descriptions)       Facts (numbers)
------------------      -------------------------       ---------------
stg_state          -->  dim_state (state, region)  -->  fact_state
stg_cause          -->  dim_cause (category)       -->  fact_cause
stg_vehicle        -->  dim_vehicle (group)        -->  fact_vehicle
stg_time           -->  dim_time_slot (is_night)   -->  fact_time
stg_road           -->  dim_road_type (group)      -->  fact_road
```

Each fact table has `year` plus a key to its dimension, and numeric columns such as `accidents`, `deaths` and `injuries`.

**Calculated columns:** `fatality_rate_calc`, `injury_rate_calc`, `persons_affected`, `fatality_category` (Low / Medium / High), `is_valid_row`.

**Reporting views:** `vw_year_summary`, `vw_state_year`, `vw_cause_year`, `vw_vehicle_year`, `vw_time_year`, `vw_road_year`.

**Stored procedure:** `usp_state_summary @from_year, @to_year`.

> Rates in this project are **deaths or injuries per 100 accidents**. They describe how severe accidents are, not the risk per person.

---

## 4. How to run the project

1. Install SQL Server (Express or Developer) and SSMS.
2. Import the 5 Excel sheets into `RoadAccidentDB` as `stg_state`, `stg_cause`, `stg_vehicle`, `stg_time`, `stg_road` using **Tasks → Import Data**.
3. Run the scripts in the `scripts` folder in numbered order:

| Order | Script | Purpose |
|-------|--------|---------|
| 1 | `01_create_database.sql` | Creates `RoadAccidentDB` |
| 2 | `02_data_quality_checks.sql` | Counts rows, blanks, distinct values; compares stored and calculated rates |
| 3 | `03_add_row_ids.sql` | Adds `row_id` to staging tables |
| 4 | `04_dimension_tables.sql` | Creates and fills the 5 dimension tables |
| 5 | `05_fact_tables.sql` | Creates and loads the 5 fact tables |
| 6 | `06_calculated_columns.sql` | Adds rates, categories and the valid-row flag |
| 7 | `07_analysis_queries.sql` | The 24 analysis queries |
| 8 | `08_views.sql` | The 6 reporting views |
| 9 | `09_stored_procedure.sql` | `usp_state_summary` |
| 10 | `10_dq_log.sql` | Data-quality log table |

If you have the original, un-deduplicated file, import it and skip the key-rebuilding logic in script 05.

---

## 5. Questions answered

| Group | Questions | SQL techniques |
|-------|-----------|----------------|
| **A. Year analysis** (Q1–Q6) | Totals by year, peak and lowest year, year-on-year change, COVID impact and recovery, growth rate (CAGR), 3-year moving average, cumulative deaths | `LAG`, `SUM() OVER`, `AVG() OVER`, CTE |
| **B. State and region** (Q7–Q12) | Top 10 states, fatality rate ranking, region comparison, top 3 states per year, states above average, change in deaths 2019 to 2023 | `RANK`, `DENSE_RANK`, `JOIN`, CTE |
| **C. Cause, vehicle, road, time** (Q13–Q19) | Cause ranking and share, driver-behaviour share, deadliest vehicle, vulnerable road users, road type share, time-slot risk, night versus day | `CASE`, share of total, `GROUP BY` |
| **D. Descriptive and quality** (Q20–Q24) | Average, min, max, standard deviation, median, outliers, fatality category counts, gap between stored and calculated rates | `STDEV`, `PERCENTILE_CONT` |

The queries are in `scripts/07_analysis_queries.sql`. Each one has its business question written as a comment above it.

---

## 6. Sample query

Which states have the highest fatality rate?

```sql
SELECT s.state_name,
       SUM(f.accidents) AS accidents,
       SUM(f.deaths)    AS deaths,
       CAST(100.0 * SUM(f.deaths)
            / NULLIF(SUM(f.accidents), 0) AS DECIMAL(6,2)) AS fatality_rate
FROM   fact_state f
JOIN   dim_state s ON s.state_key = f.state_key
GROUP BY s.state_name
ORDER BY fatality_rate DESC;
```

- `JOIN` attaches state names to the numbers.
- `NULLIF` prevents divide-by-zero errors.
- `100.0` avoids whole-number division.
- Rates are calculated from totals, never by averaging a rate column.

---

## 7. What I learned

- Check data quality before building anything, and document what you find.
- Never trust a stored rate; recalculate it from counts.
- Keep a raw staging layer so the original data is never lost.
- Use views so every tool reads the same numbers.
- Window functions (`RANK`, `LAG`) answer ranking and trend questions without collapsing rows.

## 8. Limitations

- The source is a sample with known quality problems, so the results are for practice.
- Only 25 states are included, so state totals are not national totals.
- The data is annual only, with no month, weekday or accident-level detail.
- There is no population or vehicle-registration data, so rates are per accident, not per person.
- The five tables cannot be combined, except through Year.

## 9. Next steps

- Get the original un-deduplicated dataset and reload.
- Connect **Power BI** to the six views and build the dashboard.
- Add population and vehicle data to calculate risk per person.
- Repeat the analysis in **Excel** and **Python**.
