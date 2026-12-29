# Where are house prices rising, and where can buyers still afford?

Analysis of house sales in England and Wales, 2023 to 2025, using SQL Server and Tableau.

**Live dashboard:** [View on Tableau Public](https://public.tableau.com/app/profile/harsh.singh5363/viz/house_prices_17985813689970/Dashboard1)

## Key findings
- **Fastest growth (median price, 2023 to 2025):** Halton 15.8%, County Durham 15.4%, Stoke-on-Trent 14.1%
- **Lowest median price in 2025:** Blackpool £137,625, Kingston upon Hull £145,000, County Durham £150,000
- **Home types:** terraced rose fastest (£227,000 to £240,000, about 5.7%); detached ended unchanged at £420,000
- **Stamp duty effect:** sales reached about 124,000 in March 2025, then fell to about 34,000 in April, around the 1 April threshold change in England

## Recommendation
First-time buyers on a budget could start by looking at County Durham, Hull and Stoke-on-Trent, which are in both the ten cheapest and ten fastest-growing areas. Past growth does not guarantee future growth.

## Method
1. Loaded about 2.8 million transactions into SQL Server with `BULK INSERT`
2. Checked row counts against unique transaction IDs, and fixed a year that had loaded twice
3. Kept standard (category A) sales of detached, semi-detached, terraced and flat properties, about 2.3 million rows
4. Used views, joins, CTEs and window functions (`PERCENTILE_CONT`, `RANK`, `COUNT OVER`)
5. Built the dashboard in Tableau

## Limitations
- England and Wales only
- Area rankings include only areas with at least 1,000 sales in each year
- Changes in median price can reflect which homes were sold
- Recent sales may still be added to the register

## Data
[HM Land Registry Price Paid Data](https://www.gov.uk/government/statistical-data-sets/price-paid-data-yearly-file). The raw files are too large to include here.

Contains HM Land Registry data © Crown copyright and database right 2021. This data is licensed under the Open Government Licence v3.0.
