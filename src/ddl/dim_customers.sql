-- =====================================================================================
-- Title                : DDL - Customer Dimension Table (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Creates the customer demographic lookup dimension in the
--                        bi_accelerator solution schema. Seed data lives in
--                        src/data/seed_dims.sql.
-- =====================================================================================

CREATE TABLE IF NOT EXISTS main.bi_accelerator.gld_sales_dim_customers (
    customer_id STRING NOT NULL COMMENT 'Primary key of the customer',
    customer_name STRING NOT NULL,
    customer_segment STRING NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    -- Informational primary key for Unity Catalog semantic mapping
    CONSTRAINT customer_pk PRIMARY KEY (customer_id) RELY
)
USING DELTA
TBLPROPERTIES ('delta.enableChangeDataFeed' = 'true')
COMMENT 'Dimension table containing customer demographic data.';
