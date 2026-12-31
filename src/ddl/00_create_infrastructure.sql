-- =====================================================================================
-- Title                : DDL - Catalog & Schema Bootstrap
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Ensures the workspace default catalog and the solution
--                        schema exist before any table DDL runs. Idempotent
--                        (IF NOT EXISTS): succeeds on a fresh workspace and reruns.
-- =====================================================================================

CREATE CATALOG IF NOT EXISTS main;
CREATE SCHEMA IF NOT EXISTS main.bi_accelerator;