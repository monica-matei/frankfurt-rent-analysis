/* ============================================================
   02_analysis.sql
   Project: Frankfurt Rent Analysis
   Goal: answer six business questions on asking rents in
         Hesse and Frankfurt (data: 2018-2020, ImmoScout24).
   Requires: tables created by 01_cleaning.sql
   ============================================================ */

-- Q1: Which cities in Hesse have the highest average asking rent per m2?
-- HAVING >= 100 listings: averages from very few listings are unreliable.
SELECT
    city,
    COUNT(*) AS total_listings,
    CAST(AVG(rent_per_sqm) AS decimal(10,2)) AS avg_rent_per_sqm
FROM RentAnalysis.dbo.immo_analysis
WHERE state = 'Hessen'
GROUP BY city
HAVING COUNT(*) >= 100
ORDER BY avg_rent_per_sqm DESC;

-- Q2: How did average asking rent per m2 in Frankfurt change between Sep 2018 and Feb 2020?
-- Note: each snapshot contains different listings, so this compares averages, not the same flats.
SELECT
    snapshot_month,
    COUNT(*) AS total_listings,
    ROUND(AVG(rent_per_sqm), 2) AS avg_rent_per_sqm
FROM RentAnalysis.dbo.immo_analysis
WHERE city = 'Frankfurt_am_Main'
GROUP BY snapshot_month
ORDER BY snapshot_month;

-- Q3: Does the median confirm the increase in Frankfurt, or is the mean inflated by a few expensive listings?
-- PERCENTILE_CONT(0.5) = median. The median is less sensitive to extreme values than the average.
SELECT DISTINCT
    snapshot_month,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY rent_per_sqm)
        OVER (PARTITION BY snapshot_month) AS median_rent_per_sqm
FROM RentAnalysis.dbo.immo_analysis
WHERE city = 'Frankfurt_am_Main'
ORDER BY snapshot_month;

-- Q4: How does asking rent per m2 differ by apartment size in Frankfurt?
-- Finding: small flats (<40 m2) cost almost double per m2 compared to 80-99 m2.
-- A CTE creates the size category once, then GROUP BY uses it.
WITH size_categories AS (
    SELECT
        living_space,
        rent_per_sqm,
        CASE
            WHEN living_space < 40 THEN 'Under 40'
            WHEN living_space < 60 THEN '40-59'
            WHEN living_space < 80 THEN '60-79'
            WHEN living_space < 100 THEN '80-99'
            ELSE '100+'
        END AS size_category
    FROM RentAnalysis.dbo.immo_analysis
    WHERE city = 'Frankfurt_am_Main'
)
SELECT
    size_category,
    COUNT(*) AS total_listings,
    ROUND(AVG(rent_per_sqm), 2) AS avg_rent_per_sqm
FROM size_categories
GROUP BY size_category
ORDER BY MIN(living_space);

-- Q5: Are balcony and kitchen associated with higher rent per m2? (Frankfurt, 40-99 m2)
-- Size is restricted because rent per m2 depends strongly on size (see Q4).
-- Result is an association, not a cause: location and building age are not controlled for.
SELECT
    has_balcony,
    has_kitchen,
    COUNT(*) AS total_listings,
    ROUND(AVG(rent_per_sqm), 2) AS avg_rent_per_sqm
FROM RentAnalysis.dbo.immo_analysis
WHERE city = 'Frankfurt_am_Main'
    AND living_space BETWEEN 40 AND 99
    AND has_balcony IS NOT NULL
    AND has_kitchen IS NOT NULL
GROUP BY has_balcony, has_kitchen
ORDER BY avg_rent_per_sqm DESC;

-- Q6: How did average asking rent per m2 change versus the previous snapshot, per city?
-- LAG() looks at the previous row within each city (PARTITION BY city).
-- Darmstadt and Offenbach have few listings per snapshot (63-175), so their changes may be noise.
WITH monthly AS (
    SELECT
        city,
        snapshot_month,
        COUNT(*) AS listings,
        AVG(rent_per_sqm) AS avg_rent
    FROM RentAnalysis.dbo.immo_analysis
    WHERE city IN (
        'Frankfurt_am_Main',
        'Darmstadt',
        'Wiesbaden',
        'Offenbach_am_Main'
    )
    GROUP BY city, snapshot_month
),
previous_rent AS (
    SELECT
        city,
        snapshot_month,
        listings,
        avg_rent,
        LAG(avg_rent) OVER (
            PARTITION BY city
            ORDER BY snapshot_month
        ) AS previous_avg_rent
    FROM monthly
)
SELECT
    city,
    snapshot_month,
    listings,
    ROUND(avg_rent, 2) AS avg_rent,
    ROUND(previous_avg_rent, 2) AS previous_avg_rent,
    ROUND(
        (avg_rent - previous_avg_rent)
        / NULLIF(previous_avg_rent, 0) * 100, 1
    ) AS rent_change_pct
FROM previous_rent
ORDER BY city, snapshot_month;
