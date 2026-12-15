# Frankfurt Rent Analysis

Analysis of apartment rental asking prices in Germany, with a focus on Hesse and Frankfurt, using SQL Server.

## Question
Where is rent per m² highest in Hesse, and how did asking rents in Frankfurt change between 2018 and 2020?

## Data
- Source: [Apartment rental offers in Germany (Kaggle)](https://www.kaggle.com/datasets/corrieaar/apartment-rental-offers-in-germany), scraped from ImmoScout24.
- 268,850 listings from four snapshots: Sep 2018, May 2019, Oct 2019, Feb 2020.
- Data not included. Download it from Kaggle. The data belongs to ImmoScout24 and is for research purposes only.

## Tools
SQL Server Express, SSMS (Power BI dashboard to follow)

## Data cleaning
1. Imported the CSV as raw text (`immo_raw`).
2. Created `immo_clean` with proper data types (numbers, dates, 0/1 flags).
3. Checked duplicates by `scoutId` and snapshot: 0 found.
4. Removed 333 listings (0.12%) with base rent under 50 € or over 10,000 €, or living space under 10 m² or over 400 m². Result: `immo_analysis` with 268,517 rows.
5. Added `rent_per_sqm` = base rent / living space.

## Findings
- Frankfurt am Main has the highest average base rent per m² in Hesse (18.82 €), about 38% above the second-highest, Darmstadt (13.59 €).
- Surrounding areas are much cheaper, e.g. Offenbach am Main (12.46 €).
- Median asking rent per m² in Frankfurt rose from 15.45 € (Sep 2018) to 17.05 € (Feb 2020), about +10%. The average rose faster (17.88 € to 20.37 €, about +14%), so part of the increase comes from a small number of very expensive listings pulling the mean up.
- Smaller apartments are much more expensive per m². In Frankfurt, listings under 40 m² average 29.89 €/m², almost double the 80-99 m² group (15.52 €/m²).
- Balcony and fitted kitchen show little association with rent per m² for 40-99 m² flats in Frankfurt (16.63-17.80 €/m² across the four groups). Location and building age are not controlled for, so this is not a causal effect.
- Between Oct 2019 and Feb 2020, average asking rent per m² rose 11.4% in Frankfurt but fell in Darmstadt (-5.2%), Offenbach (-8.4%) and Wiesbaden (-0.4%). Sample sizes for the smaller cities are low (63-175 listings per snapshot), so their changes should be read with caution.
- Rents vary strongly within Hesse: from 18.82 €/m² in Frankfurt am Main to 5.42 €/m² in Werra-Meißner-Kreis (cities and districts with at least 100 listings).

## Limitations
- Data is from 2018-2020 and does not reflect current rents.
- Each listing appears once, so the snapshots compare different sets of listings, not the same apartments.
- These are asking rents, not actual contracts.
- In the `city` column, values mix cities and administrative districts.
- Listings are not a random sample of the market (e.g. larger flats may stay online longer), so size distributions may not reflect the actual housing stock.

## SQL files
See the `sql/` folder.
