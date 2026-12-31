-- =====================================================================================
-- Title                : Seed Data - Gold Dimensions (Generators Only)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Populates the four Gold dimension tables with synthetic
--                        portfolio data. No long VALUES lists: every row set comes
--                        from SQL generators (sequence / explode). Rerunnable:
--                        INSERT OVERWRITE produces the same result every run.
-- =====================================================================================

-- 1) Customers: 8 synthetic accounts (fictional names only)
INSERT OVERWRITE main.bi_accelerator.gld_sales_dim_customers
WITH customer_seed AS (
    SELECT EXPLODE(ARRAY(
        STRUCT('CUST_001' AS customer_id, 'Alpha Trading Co'        AS customer_name, 'Enterprise'  AS customer_segment),
        STRUCT('CUST_002' AS customer_id, 'Beta Logistics Group'    AS customer_name, 'Enterprise'  AS customer_segment),
        STRUCT('CUST_003' AS customer_id, 'Gamma Retail Alliance'   AS customer_name, 'Mid-Market'  AS customer_segment),
        STRUCT('CUST_004' AS customer_id, 'Delta Foods Collective'  AS customer_name, 'Mid-Market'  AS customer_segment),
        STRUCT('CUST_005' AS customer_id, 'Epsilon Software Labs'   AS customer_name, 'SMB'         AS customer_segment),
        STRUCT('CUST_006' AS customer_id, 'Zeta Manufacturing Co'   AS customer_name, 'Enterprise'  AS customer_segment),
        STRUCT('CUST_007' AS customer_id, 'Eta Consulting Partners' AS customer_name, 'SMB'         AS customer_segment),
        STRUCT('CUST_008' AS customer_id, 'Theta Imports Union'     AS customer_name, 'Mid-Market'  AS customer_segment)
    )) AS c
)
SELECT cs.c.customer_id,
       cs.c.customer_name,
       cs.c.customer_segment,
       CURRENT_TIMESTAMP() AS updated_at
FROM customer_seed cs;

-- 2) Products: 5 synthetic items with pricing and unit cost baselines
INSERT OVERWRITE main.bi_accelerator.gld_sales_dim_products
WITH product_seed AS (
    SELECT EXPLODE(ARRAY(
        STRUCT('PROD_001' AS product_id, 'Enterprise Cloud Compute Suite'     AS product_name, 'Electronics' AS product_category, 'SKU-E-001' AS sku, 500.00  AS unit_price, 150.00 AS unit_cost),
        STRUCT('PROD_002' AS product_id, 'Premium Office Workspace Station'   AS product_name, 'Home Goods'  AS product_category, 'SKU-H-002' AS sku, 300.00  AS unit_price, 120.00 AS unit_cost),
        STRUCT('PROD_003' AS product_id, 'Automated Predictive Pipeline Module' AS product_name, 'Software'  AS product_category, 'SKU-S-003' AS sku, 1200.00 AS unit_price, 400.00 AS unit_cost),
        STRUCT('PROD_004' AS product_id, 'Corporate Branded Apparel Kit'      AS product_name, 'Apparel'     AS product_category, 'SKU-A-004' AS sku, 50.00   AS unit_price, 15.00  AS unit_cost),
        STRUCT('PROD_005' AS product_id, 'Industrial Sensor Node Hardware'    AS product_name, 'Electronics' AS product_category, 'SKU-E-005' AS sku, 150.00  AS unit_price, 65.00  AS unit_cost)
    )) AS p
)
SELECT ps.p.product_id,
       ps.p.product_name,
       ps.p.product_category,
       ps.p.sku,
       ps.p.unit_price,
       ps.p.unit_cost
FROM product_seed ps;

-- 3) Locations: 5 public country reference points for map rendering
INSERT OVERWRITE main.bi_accelerator.gld_sales_dim_locations
WITH location_seed AS (
    SELECT EXPLODE(ARRAY(
        STRUCT('LOC_001' AS location_id, 'United States' AS country, 'North America' AS region, 37.0902  AS latitude, -95.7129 AS longitude),
        STRUCT('LOC_002' AS location_id, 'United Kingdom' AS country, 'Western Europe' AS region, 55.3781 AS latitude, -3.4360  AS longitude),
        STRUCT('LOC_003' AS location_id, 'Germany'        AS country, 'Western Europe' AS region, 51.1657  AS latitude, 10.4515 AS longitude),
        STRUCT('LOC_004' AS location_id, 'Japan'          AS country, 'East Asia'     AS region, 36.2048  AS latitude, 138.2529 AS longitude),
        STRUCT('LOC_005' AS location_id, 'Brazil'         AS country, 'South America'  AS region, -14.2350 AS latitude, -51.9253 AS longitude)
    )) AS l
)
SELECT ls.l.location_id,
       ls.l.country,
       ls.l.region,
       ls.l.latitude,
       ls.l.longitude
FROM location_seed ls;

-- 4) Dates: full 2025-2026 calendar (730 days) via sequence + explode
INSERT OVERWRITE main.bi_accelerator.gld_sales_dim_dates
WITH calendar_seed AS (
    SELECT EXPLODE(SEQUENCE(DATE'2025-01-01', DATE'2026-12-31', INTERVAL 1 DAY)) AS calendar_date
)
SELECT CAST(DATE_FORMAT(d.calendar_date, 'yyyyMMdd') AS INT) AS date_id,
       d.calendar_date,
       YEAR(d.calendar_date) AS calendar_year,
       MONTH(d.calendar_date) AS calendar_month,
       CONCAT('Q', CAST(QUARTER(d.calendar_date) AS STRING)) AS calendar_quarter,
       DATE_FORMAT(d.calendar_date, 'EEEE') AS day_of_week
FROM calendar_seed d;