# 🏢 Unified Lakehouse BI Accelerator — Portfolio Pilot

| Architecture Layer | Core Technology Stack | Framework Component |
| :--- | :--- | :--- |
| **🚀 Governance & Storage** | Databricks Unity Catalog (Free Edition) | Delta Lake Star Schema (Gold layer) |
| **🔄 DevOps & IaC** | Declarative Automation Bundle (DAB) | Single-target CLI deployment + CI validation |
| **📊 Semantic Layer** | Unity Catalog Metric View | Shared KPIs: Gross Sales, Net Revenue, Margin % |
| **📈 Visualization** | AI/BI Dashboard (Lakeview) | Declarative multi-widget grid, map + time series |
| **🧠 Conversational Analytics** | Genie Agent | Text-to-SQL over the governed schema |

A **portfolio pilot** running on **Databricks Free Edition** (serverless only, one
2X-Small SQL warehouse, one catalog) demonstrating how a centralized star-schema
semantic layer removes duplicated BI logic: the AI/BI dashboard and the Genie
Agent read the same Unity Catalog tables and the same metric view, so every
metric is defined once and consumed everywhere.

The Azure enterprise topology (multi-environment catalog separation,
service-principal CI/CD, Data Factory global orchestration) is **reference
architecture**: informative for design, deliberately not deployed here.

All data is **synthetic**, produced by SQL generators (`SEQUENCE` / `EXPLODE` /
`RANGE`). No real or production data is referenced.

---

## 📐 Data Model — Gold Star Schema

Schema `main.bi_accelerator`; the medallion layer is expressed by the `gld_`
table prefix, not by separate schemas:

* `gld_sales_fct_sales` — fact, 1,000 synthetic transactions across 2025–2026
* `gld_sales_dim_customers`, `gld_sales_dim_products`, `gld_sales_dim_locations`,
  `gld_sales_dim_dates` — dimensions
* `mtv_sales_kpis` — Unity Catalog metric view: `gross_sales`, `net_revenue` and
  `margin_pct`, consumed by both the dashboard and Genie

Primary keys are informational `RELY`; foreign keys are `NOT ENFORCED RELY`.
Delta Lake does not enforce constraints at write time — the declared keys give
the query optimizer and the Genie Agent an explicit relational map and remove
structural join ambiguity (no stronger claim is made).

---

## 📁 Repository Layout

```text
├── databricks.yml                        # Bundle root config (single default target)
├── resources/
│   ├── deploy_bi_accelerator.yml         # ONDEMAND-BI-ACCELERATOR-DEPLOY job (9 sequential SQL tasks)
│   ├── sales_dashboard.yml               # dash_sales_performance resource wrapper
│   └── sales_genie.yml                   # genie_sales_analytics resource wrapper (genie_spaces)
├── src/
│   ├── ddl/                              # CREATE TABLE + metric view DDL (no seed data)
│   ├── data/                            # Synthetic seed generators (dims + fact)
│   ├── dashboards/                       # .lvdash.json — authored in UI, exported via bundle generate
│   └── genie/                            # .geniespace.json — authored in UI, exported via bundle generate
├── .github/workflows/validate-bundle.yml # CI: bundle validate from repo root
└── README.md
```

---

## 🚀 Deployment (CLI, run from repo root)

Replace the entire `<YOUR_WAREHOUSE_ID>` placeholder with the id of the 2X-Small
SQL warehouse.

```bash
# First deploy of the data layer. The dashboard and Genie JSON files do not
# exist until bundle generate has run, so temporarily move
# resources/sales_dashboard.yml and resources/sales_genie.yml out of resources/:
databricks bundle validate --target default --var warehouse_id=<YOUR_WAREHOUSE_ID>
databricks bundle deploy  --target default --var warehouse_id=<YOUR_WAREHOUSE_ID>

# Run the deployed job ONDEMAND-BI-ACCELERATOR-DEPLOY once: it creates the
# tables, seeds the synthetic data and creates the metric view.

# Author dash_sales_performance and genie_sales_analytics in the UI, then
# export both into the repository (restores the two wrapper resources):
databricks bundle generate --target default --var warehouse_id=<YOUR_WAREHOUSE_ID>

# Full-bundle validate + deploy (dashboard and Genie included):
databricks bundle validate --target default --var warehouse_id=<YOUR_WAREHOUSE_ID>
databricks bundle deploy  --target default --var warehouse_id=<YOUR_WAREHOUSE_ID>
```

CI (GitHub Actions) validates the bundle on every push/PR to `main` using the
repository secrets `DATABRICKS_HOST`, `DATABRICKS_TOKEN` and
`DATABRICKS_WAREHOUSE_ID`; no credentials or identifiers are stored in the
repository.

---

## 📊 Dashboard — dash_sales_performance

![AI/BI dashboard rendered](Dashboard.png)

Deployed AI/BI dashboard, fully driven by the shared metric view: KPI counters
for Gross Sales / Net Revenue / Margin %, an online-vs-offline net-revenue
time series with yearly/monthly/weekly drill, gross-sales mix by product
category, gross sales by region, a customer performance table, and a global
filter header (year, customer segment, product category, region).

---

## 🧠 Conversational Analytics — genie_sales_analytics

![Genie Agent answering a sales question](Genie.png)

The Genie Agent answers natural-language questions over the same governed
schema and the same metric view — no re-defined BI logic. Supported examples:
total gross sales vs net revenue for 2026, net revenue year-over-year,
margin by channel, top enterprise customers by gross sales.

---

## 🗺️ Reference Architecture (not deployed)

The following enterprise patterns were intentionally left out because the target
platform is Databricks Free Edition (one workspace, one catalog, serverless
only, no service principals): dev/qa/prd catalog separation, service-principal
CI/CD, and Azure Data Factory global orchestration. In an enterprise Azure
deployment these would layer on top of the same semantic model unchanged.

## 🔮 Roadmap

* Delta Sharing for zero-copy consumption by external analytics endpoints.
* Genie trusted assets for audited period-over-period query templates.
