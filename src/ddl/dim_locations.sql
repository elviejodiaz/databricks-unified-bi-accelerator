-- =====================================================================================
-- Title                : DDL - Locations Dimension Table (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Provisions geolocation lookups mapping regions to exact
--                        geospatial nodes for visual map rendering. Seed data lives
--                        in src/data/seed_dims.sql.
-- =====================================================================================

CREATE TABLE IF NOT EXISTS main.bi_accelerator.gld_sales_dim_locations (
    location_id STRING NOT NULL COMMENT 'Primary key of geographic location',
    country STRING NOT NULL,
    region STRING NOT NULL COMMENT 'Regional territory breakdown',
    latitude DOUBLE NOT NULL COMMENT 'Geospatial coordinate node',
    longitude DOUBLE NOT NULL COMMENT 'Geospatial coordinate node',
    -- Informational primary key for Unity Catalog semantic mapping
    CONSTRAINT location_pk PRIMARY KEY (location_id) RELY
)
USING DELTA
COMMENT 'Geographic location lookup parameters for map rendering and spatial groupings.';
