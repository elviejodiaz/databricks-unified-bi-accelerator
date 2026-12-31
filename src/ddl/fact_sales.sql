-- =====================================================================================
-- Title                : DDL - Sales Transaction Fact Table (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Creates the central analytical transaction fact table with
--                        informational foreign keys to the four dimensions. Seed data
--                        is generated in src/data/seed_fact.sql.
-- =====================================================================================

CREATE TABLE IF NOT EXISTS main.bi_accelerator.gld_sales_fct_sales (
    sale_id STRING NOT NULL,
    customer_id STRING NOT NULL COMMENT 'FK to gld_sales_dim_customers',
    product_id STRING NOT NULL COMMENT 'FK to gld_sales_dim_products',
    location_id STRING NOT NULL COMMENT 'FK to gld_sales_dim_locations',
    date_id INT NOT NULL COMMENT 'FK to gld_sales_dim_dates',
    sales_channel STRING NOT NULL,
    quantity INT NOT NULL,
    total_amount DOUBLE NOT NULL,
    -- Informational foreign keys with the RELY optimizer hint for Unity Catalog
    -- semantic mapping (constraints are NOT ENFORCED by design on Delta Lake)
    CONSTRAINT sales_customer_fk FOREIGN KEY (customer_id) REFERENCES main.bi_accelerator.gld_sales_dim_customers (customer_id) NOT ENFORCED RELY,
    CONSTRAINT sales_product_fk FOREIGN KEY (product_id) REFERENCES main.bi_accelerator.gld_sales_dim_products (product_id) NOT ENFORCED RELY,
    CONSTRAINT sales_location_fk FOREIGN KEY (location_id) REFERENCES main.bi_accelerator.gld_sales_dim_locations (location_id) NOT ENFORCED RELY,
    CONSTRAINT sales_date_fk FOREIGN KEY (date_id) REFERENCES main.bi_accelerator.gld_sales_dim_dates (date_id) NOT ENFORCED RELY
)
USING DELTA
COMMENT 'Fact table storing granular financial commerce transactions.';
