-- ============================================================
-- 00_create_catalog_schemas_volumes.sql
--
-- One-time Unity Catalog bootstrap for EcoResilience AI.
-- Run this FIRST in any new workspace — before any ingestion, RAG,
-- DLT, UC function, or agent-deploy notebook.
--
-- Every statement is idempotent (IF NOT EXISTS), so it's safe to re-run.
--
-- Why this file exists: the catalog itself, the `dlt`/`gold` schemas,
-- and all Volumes were created manually (via UI/CLI) in the hackathon
-- workspace and never captured in code. `bronze`/`silver` ARE already
-- created idempotently inline by several ingestion notebooks
-- (CREATE SCHEMA IF NOT EXISTS), but having one consolidated script
-- removes the "what manual step did I forget" risk on a fresh workspace.
-- ============================================================

-- 1. Catalog
CREATE CATALOG IF NOT EXISTS eco_resilience
  COMMENT 'EcoResilience AI — agentic disaster-recovery assistant for NSW small businesses';

-- 2. Schemas (medallion layers)
CREATE SCHEMA IF NOT EXISTS eco_resilience.bronze
  COMMENT 'Raw ingested data: ABN lookups, ABS industry/POA refs, CSIRO climate, DRFA PDFs (parsed + RAG chunks)';

CREATE SCHEMA IF NOT EXISTS eco_resilience.silver
  COMMENT 'Cleaned/joined tables + UC functions exposed to the agent as tools (weather, hazards, climate, RAG, grant PDF, ABN verify)';

CREATE SCHEMA IF NOT EXISTS eco_resilience.dlt
  COMMENT 'Delta Live Tables pipeline output: landing volume + bronze/silver/gold DLT tables for weather & hazards refresh';

CREATE SCHEMA IF NOT EXISTS eco_resilience.gold
  COMMENT 'Curated business-facing tables: business details, resilience scores, supplier relationships, Genie space views';

-- 3. Volumes
-- Referenced as plain filesystem paths (/Volumes/...) by the ingestion
-- and RAG notebooks, so they must exist before those notebooks run.

CREATE VOLUME IF NOT EXISTS eco_resilience.bronze.raw_docs
  COMMENT 'Source DRFA policy PDFs for the NEMA RAG pipeline — src/rag/ingest_drfa_rag.py';

CREATE VOLUME IF NOT EXISTS eco_resilience.bronze.raw_geo
  COMMENT 'POA_2021_AUST_GDA2020_SHP.zip postcode boundary shapefile — src/ingestion/ingest_abs_poa.py';

CREATE VOLUME IF NOT EXISTS eco_resilience.bronze.raw_climate
  COMMENT 'CSIRO climate projection station data — src/ingestion/ingest_csiro_stations.py';

CREATE VOLUME IF NOT EXISTS eco_resilience.bronze.raw_abn_data
  COMMENT 'Raw ABN lookup snapshots — src/ingestion/ingest_abn_details.py';

CREATE VOLUME IF NOT EXISTS eco_resilience.dlt.landing
  COMMENT 'DLT landing zone for incoming weather/hazards API payloads — src/dlt/api_to_landing.py';

-- 4. (Optional) Grants — uncomment and edit if anyone besides you needs
--    access on this workspace. Skip if you're the only principal.
-- GRANT USE CATALOG, USE SCHEMA, CREATE TABLE, CREATE VOLUME, CREATE FUNCTION
--   ON CATALOG eco_resilience TO `some_group_or_user`;

-- ============================================================
-- Verify
-- ============================================================
SHOW SCHEMAS IN eco_resilience;
SHOW VOLUMES IN eco_resilience.bronze;
SHOW VOLUMES IN eco_resilience.dlt;
