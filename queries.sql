-- UK house prices, 2023 to 2025 (SQL Server)
-- Change the file paths below to where you saved the yearly files.

IF DB_ID('houseprices') IS NULL CREATE DATABASE houseprices;
GO
USE houseprices;
GO

-- 1. Raw table (the files have no header row)
DROP TABLE IF EXISTS sales_raw;
CREATE TABLE sales_raw (
  transaction_id VARCHAR(50), price VARCHAR(20), sale_date VARCHAR(30),
  postcode VARCHAR(10), property_type VARCHAR(5), new_build VARCHAR(5),
  tenure VARCHAR(5), paon NVARCHAR(200), saon NVARCHAR(200),
  street NVARCHAR(200), locality NVARCHAR(200), town NVARCHAR(100),
  district NVARCHAR(100), county NVARCHAR(100), category VARCHAR(5),
  record_status VARCHAR(10));
GO

-- 2. Load each year once
BULK INSERT sales_raw FROM 'C:\house_project\pp-2023.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
BULK INSERT sales_raw FROM 'C:\house_project\pp-2024.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
BULK INSERT sales_raw FROM 'C:\house_project\pp-2025.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO

-- 3. Check for duplicates: the two counts should match
SELECT LEFT(sale_date,4) AS sale_year, COUNT(*) AS rows_loaded,
  COUNT(DISTINCT transaction_id) AS real_sales
FROM sales_raw GROUP BY LEFT(sale_date,4) ORDER BY sale_year;
GO

-- 4. Clean: standard sales of four home types
DROP TABLE IF EXISTS sales;
SELECT CAST(price AS BIGINT) AS price,
  CAST(LEFT(sale_date,10) AS DATE) AS sale_date,
  YEAR(CAST(LEFT(sale_date,10) AS DATE)) AS sale_year,
  property_type, new_build, tenure, town, district, county
INTO sales
FROM sales_raw
WHERE category = 'A' AND property_type IN ('D','S','T','F');
GO

DROP TABLE IF EXISTS property_types;
CREATE TABLE property_types (code CHAR(1), name VARCHAR(20));
INSERT INTO property_types VALUES
('D','Detached'), ('S','Semi-detached'), ('T','Terraced'), ('F','Flat');
GO

-- A. Median price by county and year
DROP VIEW IF EXISTS county_year;
GO
CREATE VIEW county_year AS
SELECT DISTINCT county, sale_year,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price)
    OVER (PARTITION BY county, sale_year) AS median_price,
  COUNT(*) OVER (PARTITION BY county, sale_year) AS sales
FROM sales;
GO

-- B. County growth, 2023 to 2025
DROP VIEW IF EXISTS county_growth;
GO
CREATE VIEW county_growth AS
WITH g AS (
  SELECT county,
    MAX(CASE WHEN sale_year = 2023 THEN median_price END) AS price_2023,
    MAX(CASE WHEN sale_year = 2025 THEN median_price END) AS price_2025,
    MIN(sales) AS fewest_sales
  FROM county_year GROUP BY county)
SELECT county, price_2023, price_2025,
  ROUND(100.0 * (price_2025 - price_2023) / price_2023, 1) AS growth_pct,
  RANK() OVER (ORDER BY (price_2025 - price_2023) / price_2023 DESC) AS growth_rank
FROM g WHERE fewest_sales >= 1000;
GO

-- C. Median price by home type
DROP VIEW IF EXISTS type_year;
GO
CREATE VIEW type_year AS
SELECT DISTINCT t.name AS property_type, s.sale_year,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY s.price)
    OVER (PARTITION BY t.name, s.sale_year) AS median_price
FROM sales s
JOIN property_types t ON s.property_type = t.code;
GO

-- D. Number of sales each month
DROP VIEW IF EXISTS monthly_sales;
GO
CREATE VIEW monthly_sales AS
SELECT DATEFROMPARTS(YEAR(sale_date), MONTH(sale_date), 1) AS sale_month,
  COUNT(*) AS sales
FROM sales
GROUP BY DATEFROMPARTS(YEAR(sale_date), MONTH(sale_date), 1);
GO

-- Results
SELECT * FROM county_growth ORDER BY growth_rank;
SELECT * FROM type_year ORDER BY property_type, sale_year;
SELECT * FROM monthly_sales ORDER BY sale_month;
