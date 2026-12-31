-- =====================================================================================
-- Title                : DDL - Date Dimension Table (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Creates the time intelligence lookup dimension. The calendar
--                        is populated by generators in src/data/seed_dims.sql.
-- =====================================================================================

CREATE TABLE IF NOT EXISTS main.bi_accelerator.gld_sales_dim_dates (
    date_id INT NOT NULL COMMENT 'Surrogate key format YYYYMMDD',
    calendar_date DATE NOT NULL,
    calendar_year INT NOT NULL,
    calendar_month INT NOT NULL,
    calendar_quarter STRING NOT NULL,
    day_of_week STRING NOT NULL,
    -- Informational primary key for Unity Catalog semantic mapping
    CONSTRAINT date_pk PRIMARY KEY (date_id) RELY
)
USING DELTA
COMMENT 'Standard time intelligence dimension table.';
