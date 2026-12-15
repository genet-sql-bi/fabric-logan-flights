-- =====================================================================
-- Gold layer: star schema for Logan Airport flight performance
-- Notebook: nb_gold (Microsoft Fabric, Spark SQL)
-- Source:   flights_silver (lakehouse lh_logan)
-- Output:   dim_date, dim_carrier, fact_flights (Delta tables)
-- In the notebook each statement runs in its own %%sql cell.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. dim_date
-- Full 2025 calendar so later months and other facts (work orders)
-- share one date table. DateKey (yyyymmdd) joins to the fact tables.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_date AS
SELECT d                                        AS `Date`,
       CAST(date_format(d, 'yyyyMMdd') AS INT)  AS DateKey,
       year(d)                                  AS Year,
       month(d)                                 AS MonthNum,
       date_format(d, 'MMM')                    AS Month,
       date_format(d, 'yyyy-MM')                AS YearMonth,
       dayofweek(d)                             AS WeekdayNum,
       date_format(d, 'EEE')                    AS Weekday
FROM (SELECT explode(sequence(DATE'2025-01-01', DATE'2025-12-31')) AS d);


-- ---------------------------------------------------------------------
-- 2. dim_carrier
-- Distinct airline codes from Silver.
-- CarrierName is a placeholder until the BTS carrier lookup is loaded
-- (BTS site was down on Dec 14, 2026).
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_carrier AS
SELECT DISTINCT
       OP_UNIQUE_CARRIER AS CarrierCode,
       OP_UNIQUE_CARRIER AS CarrierName   -- placeholder until BTS lookup is loaded
FROM flights_silver;


-- ---------------------------------------------------------------------
-- 3. fact_flights
-- One row per Logan flight, with keys to dim_date and dim_carrier,
-- plus delay, cancellation and delay-cause measures.
-- ---------------------------------------------------------------------
CREATE OR REPLACE TABLE fact_flights AS
SELECT CAST(date_format(FlightDate, 'yyyyMMdd') AS INT) AS DateKey,
       OP_UNIQUE_CARRIER     AS CarrierCode,
       Direction,
       OtherAirport,
       CRS_DEP_TIME          AS SchedDepTime,
       DelayMinutes,
       IsLate15,
       IsCancelled,
       IsDiverted,
       CANCELLATION_CODE     AS CancelCode,
       CARRIER_DELAY         AS CarrierDelayMin,
       WEATHER_DELAY         AS WeatherDelayMin,
       NAS_DELAY             AS NASDelayMin,
       SECURITY_DELAY        AS SecurityDelayMin,
       LATE_AIRCRAFT_DELAY   AS LateAircraftDelayMin,
       DISTANCE              AS Distance
FROM flights_silver;


-- ---------------------------------------------------------------------
-- 4. Data quality checks
-- Fact row count must match flights_silver; every fact row must find
-- its date and carrier (orphans = 0).
-- Jan 2025 result: 21,246 fact rows, 365 dates, 12 carriers, 0 orphans.
-- ---------------------------------------------------------------------
SELECT 'fact rows' AS check_name, COUNT(*) AS result FROM fact_flights
UNION ALL
SELECT 'dates in dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'carriers in dim_carrier', COUNT(*) FROM dim_carrier
UNION ALL
SELECT 'orphan dates', COUNT(*)
FROM fact_flights f LEFT ANTI JOIN dim_date d ON f.DateKey = d.DateKey
UNION ALL
SELECT 'orphan carriers', COUNT(*)
FROM fact_flights f LEFT ANTI JOIN dim_carrier c ON f.CarrierCode = c.CarrierCode;