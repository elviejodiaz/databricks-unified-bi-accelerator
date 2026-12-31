-- =====================================================================================
-- Title                : DDL - Product Dimension Table (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Defines product inventory categorization metrics alongside
--                        financial pricing and unit cost structures. Seed data lives
--                        in src/data/seed_dims.sql.
-- =====================================================================================

CREATE TABLE IF NOT EXISTS main.bi_accelerator.gld_sales_dim_products (
    product_id STRING NOT NULL COMMENT 'Primary key of product',
    product_name STRING NOT NULL,
    product_category STRING NOT NULL,
    sku STRING NOT NULL,
    unit_price DOUBLE NOT NULL COMMENT 'Selling price point per unit',
    unit_cost DOUBLE NOT NULL COMMENT 'Base cost per unit',
    -- Informational primary key for Unity Catalog semantic mapping
    CONSTRAINT product_pk PRIMARY KEY (product_id) RELY
)
USING DELTA
COMMENT 'Dimension table containing product definitions and core cost baselines.';
