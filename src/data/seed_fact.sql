-- =====================================================================================
-- Title                : Seed Data - Gold Sales Fact (Generator Only)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Generates 1,000 synthetic transactions spread evenly over
--                        2025-2026 (enables year-over-year comparisons). Key
--                        assignment is deterministic (modulo), so every foreign key
--                        resolves to a seeded dimension row: orphan risk is zero by
--                        construction and reruns are reproducible.
-- =====================================================================================

INSERT OVERWRITE main.bi_accelerator.gld_sales_fct_sales
WITH transaction_seed AS (
    SELECT r.id AS row_number,
           CONCAT('TX_', LPAD(CAST(10001 + r.id AS STRING), 5, '0')) AS sale_id,
           CONCAT('CUST_', LPAD(CAST(1 + (r.id * 7) % 8 AS STRING), 3, '0')) AS customer_id,
           CONCAT('PROD_', LPAD(CAST(1 + (r.id * 3) % 5 AS STRING), 3, '0')) AS product_id,
           CONCAT('LOC_', LPAD(CAST(1 + (r.id * 2) % 5 AS STRING), 3, '0')) AS location_id,
           CAST(DATE_FORMAT(DATE_ADD(DATE'2025-01-01', CAST(r.id % 730 AS INT)), 'yyyyMMdd') AS INT) AS date_id,
           CASE WHEN r.id % 2 = 0 THEN 'ONLINE' ELSE 'OFFLINE' END AS sales_channel,
           10 + r.id % 40 AS quantity
    FROM RANGE(1000) r
)
SELECT t.sale_id,
       t.customer_id,
       t.product_id,
       t.location_id,
       t.date_id,
       t.sales_channel,
       t.quantity,
       ROUND(t.quantity * p.unit_price * (1 - (t.row_number % 5) * 0.01), 2) AS total_amount
FROM transaction_seed t
JOIN main.bi_accelerator.gld_sales_dim_products p
  ON t.product_id = p.product_id;