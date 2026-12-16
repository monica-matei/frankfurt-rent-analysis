# Frankfurt Rent Analysis

SQL Server and Power BI analysis of apartment rental asking prices in Germany, with a focus on Hesse and Frankfurt.

## Business questions
1. Which cities and districts in Hesse have the highest asking rent per m²?
2. How did asking rents in Frankfurt change between 2018 and 2020?
3. Does the median confirm that increase, or is the average inflated by a few expensive listings?
4. How does rent per m² differ by apartment size?
5. Are a balcony or a kitchen associated with higher rent per m²?
6. How did rents change between snapshots in Frankfurt, Darmstadt, Wiesbaden and Offenbach?

## Data
- Source: [Apartment rental offers in Germany (Kaggle)](https://www.kaggle.com/datasets/corrieaar/apartment-rental-offers-in-germany), scraped from ImmoScout24.
- 268,850 listings from four snapshots: Sep 2018, May 2019, Oct 2019, Feb 2020.
- Rent figures are base rent (without utilities).
- Data not included. Download it from Kaggle. The data belongs to ImmoScout24 and is for research purposes only.

## Tools
SQL Server Express, SSMS, Power BI. Techniques: aggregation (GROUP BY / HAVING), CTEs, CASE, window functions (LAG, PERCENTILE_CONT).

## Data cleaning (`sql/01_cleaning.sql`)
1. Imported the CSV as raw text (`immo_raw`) and kept it untouched.
2. Created `immo_clean` with proper data types (numbers, dates, 0/1 flags) using `TRY_CAST`.
3. Checked that no rows were lost (268,850 in both tables) and counted missing values (0 for rent and living space).
4. Checked duplicates by `scoutId` and snapshot: 0 found.
5. Removed 333 listings (0.12%) with base rent under 50 € or over 10,000 €, or living space under 10 m² or over 400 m². Result: `immo_analysis` with 268,517 rows.
6. Added `rent_per_sqm` = base rent / living space, to compare flats of different sizes.

## Findings (`sql/02_analysis.sql`)
- **Regional differences:** Frankfurt am Main has the highest average asking rent per m² in Hesse (18.82 €), about 38% above Darmstadt (13.59 €). The lowest among cities and districts with at least 100 listings is Werra-Meißner-Kreis (5.42 €), roughly 3.5 times cheaper than Frankfurt.
- **Frankfurt over time:** the average rose from 17.88 € (Sep 2018) to 20.37 € (Feb 2020), about +14%. The median rose from 15.45 € to 17.05 €, about +10%, so part of the average's increase comes from a few very expensive listings.
- **Size effect:** in Frankfurt, flats under 40 m² average 29.89 €/m², almost double the 80-99 m² group (15.52 €/m²).
- **Amenities:** for 40-99 m² flats in Frankfurt, balcony and kitchen show little association with rent per m² (16.63-17.80 € across the four groups). Location and building age are not controlled for, so this is not a causal effect.
- **City comparison:** between Oct 2019 and Feb 2020, the average rose 11.4% in Frankfurt but fell in Darmstadt (-5.2%), Offenbach (-8.4%) and Wiesbaden (-0.4%). Darmstadt and Offenbach have only 63-175 listings per snapshot, so their changes may be noise.

## Dashboard
![Dashboard](dashboard.png)

Power BI dashboard built on aggregated results from the SQL analysis (no individual listings are included). File: `Frankfurt-rent-dashboard.pbix`.

- **KPIs:** average asking rent in Frankfurt across all four snapshots (18.82 €/m²), median asking rent in Feb 2020 (17.05 €/m², about +10% vs Sep 2018), and average asking rent for flats under 40 m² (29.89 €/m²). The first two cards cover different periods and should not be compared directly.
- **Charts:** rent by city/district, rent by flat size, average vs median rent over time, and rent by balcony/kitchen.

## Limitations
- Data is from 2018-2020 and does not reflect current rents.
- Each listing appears once, so snapshots compare different sets of listings, not the same apartments.
- These are asking rents, not actual contracts.
- Listings are not a random sample of the market (e.g. larger flats may stay online longer), so size distributions may not reflect the real housing stock.
- The `city` column mixes cities and administrative districts (Kreise).

## SQL files
- `sql/01_cleaning.sql`: import check, type conversion, quality checks, analysis table.
- `sql/02_analysis.sql`: the six business questions.
