/* ============================================================
   01_cleaning.sql
   Project: Frankfurt Rent Analysis
   Goal: turn the raw text import into a clean, typed table
         and an analysis table without impossible values.
   ============================================================ */

-- STEP 1: Create immo_clean from immo_raw.
-- The raw table is all text. Here we convert to proper types
-- so we can calculate averages and sort dates correctly.
DROP TABLE IF EXISTS RentAnalysis.dbo.immo_clean;
GO

SELECT
    TRY_CAST(scoutId AS bigint)              AS scoutId,
    CAST([date] AS nvarchar(20))             AS snapshot_label,
    -- Convert text labels like 'Sep18' into real dates
    CASE CAST([date] AS nvarchar(20))
        WHEN 'Sep18' THEN DATEFROMPARTS(2018, 9, 1)
        WHEN 'May19' THEN DATEFROMPARTS(2019, 5, 1)
        WHEN 'Oct19' THEN DATEFROMPARTS(2019, 10, 1)
        WHEN 'Feb20' THEN DATEFROMPARTS(2020, 2, 1)
    END                                      AS snapshot_month,
    CAST(regio1 AS nvarchar(100))            AS state,
    CAST(regio2 AS nvarchar(100))            AS city,
    CAST(regio3 AS nvarchar(200))            AS district,
    CAST(geo_plz AS nvarchar(10))            AS zip,
    TRY_CAST(baseRent AS decimal(12,2))      AS base_rent,
    TRY_CAST(totalRent AS decimal(12,2))     AS total_rent,
    TRY_CAST(livingSpace AS decimal(10,2))   AS living_space,
    TRY_CAST(noRooms AS decimal(5,1))        AS rooms,
    TRY_CAST(yearConstructed AS int)         AS year_constructed,
    CAST(typeOfFlat AS nvarchar(100))        AS flat_type,
    -- Turn 'True'/'False' text into 1/0 so we can use AVG and SUM
    CASE WHEN balcony    = 'True' THEN 1 WHEN balcony    = 'False' THEN 0 END AS has_balcony,
    CASE WHEN hasKitchen = 'True' THEN 1 WHEN hasKitchen = 'False' THEN 0 END AS has_kitchen
INTO RentAnalysis.dbo.immo_clean
FROM RentAnalysis.dbo.immo_raw;
GO

-- STEP 2: Check that no rows were lost (both should be 268850).
SELECT COUNT(*) AS raw_rows   FROM RentAnalysis.dbo.immo_raw;
SELECT COUNT(*) AS clean_rows FROM RentAnalysis.dbo.immo_clean;
GO

-- STEP 3: Quality checks (count only, nothing is deleted yet).
-- These numbers go into the README.
SELECT
    SUM(CASE WHEN base_rent IS NULL THEN 1 ELSE 0 END)    AS rent_missing,
    SUM(CASE WHEN base_rent < 50 THEN 1 ELSE 0 END)       AS rent_under_50,
    SUM(CASE WHEN base_rent > 10000 THEN 1 ELSE 0 END)    AS rent_over_10000,
    SUM(CASE WHEN living_space IS NULL THEN 1 ELSE 0 END) AS space_missing,
    SUM(CASE WHEN living_space < 10 THEN 1 ELSE 0 END)    AS space_under_10,
    SUM(CASE WHEN living_space > 400 THEN 1 ELSE 0 END)   AS space_over_400
FROM RentAnalysis.dbo.immo_clean;

-- Duplicates: the same scoutId twice in the same snapshot
SELECT COUNT(*) AS duplicate_rows
FROM (
    SELECT ROW_NUMBER() OVER (
        PARTITION BY scoutId, snapshot_label
        ORDER BY (SELECT NULL)) AS rn
    FROM RentAnalysis.dbo.immo_clean
) t
WHERE rn > 1;
GO

-- STEP 4: Create immo_analysis.
-- Keep only plausible listings and add rent per m2,
-- the main metric for comparing flats of different sizes.
DROP TABLE IF EXISTS RentAnalysis.dbo.immo_analysis;
GO

SELECT
    *,
    CAST(base_rent / living_space AS decimal(10,2)) AS rent_per_sqm
INTO RentAnalysis.dbo.immo_analysis
FROM RentAnalysis.dbo.immo_clean
WHERE base_rent BETWEEN 50 AND 10000
  AND living_space BETWEEN 10 AND 400;
GO

SELECT COUNT(*) AS rows_kept FROM RentAnalysis.dbo.immo_analysis;
