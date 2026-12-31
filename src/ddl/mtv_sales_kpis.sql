-- =====================================================================================
-- Title                : DDL - Sales KPI Metric View (Gold)
-- Bundle               : databricks-unified-bi-accelerator
-- Author               : elviejodiaz
-- Purpose/Description  : Creates the shared Unity Catalog metric view that defines
--                        Gross Sales, Net Revenue and Margin % once, so the AI/BI
--                        dashboard and the Genie Agent consume identical metric
--                        definitions. Star joins to the four dimensions are many-to-
--                        one by primary key (informational PK RELY constraints in
--                        the DDL), so the rely assertion is safe.
-- Note                 : CREATE OR REPLACE keeps the deploy job rerunnable; the
--                        bundle owns the view, so permissions are reset on deploy.
-- =====================================================================================

CREATE OR REPLACE VIEW main.bi_accelerator.mtv_sales_kpis
WITH METRICS
LANGUAGE YAML
AS $$
version: 1.1
source: main.bi_accelerator.gld_sales_fct_sales
comment: Shared sales KPI definitions over the Gold star schema (synthetic portfolio data)
joins:
  - name: customers
    source: main.bi_accelerator.gld_sales_dim_customers
    on: source.customer_id = customers.customer_id
    cardinality: many_to_one
    rely:
      at_most_one_match: true
  - name: products
    source: main.bi_accelerator.gld_sales_dim_products
    on: source.product_id = products.product_id
    cardinality: many_to_one
    rely:
      at_most_one_match: true
  - name: locations
    source: main.bi_accelerator.gld_sales_dim_locations
    on: source.location_id = locations.location_id
    cardinality: many_to_one
    rely:
      at_most_one_match: true
  - name: dates
    source: main.bi_accelerator.gld_sales_dim_dates
    on: source.date_id = dates.date_id
    cardinality: many_to_one
    rely:
      at_most_one_match: true
dimensions:
  - name: sales_channel
    expr: source.sales_channel
    synonyms:
      - channel
  - name: customer_name
    expr: customers.customer_name
  - name: customer_segment
    expr: customers.customer_segment
  - name: product_category
    expr: products.product_category
  - name: region
    expr: locations.region
  - name: country
    expr: locations.country
  - name: calendar_year
    expr: dates.calendar_year
  - name: calendar_month
    expr: dates.calendar_month
  - name: calendar_quarter
    expr: dates.calendar_quarter
  - name: calendar_date
    expr: dates.calendar_date
measures:
  - name: gross_sales
    expr: SUM(source.total_amount)
    comment: Sum of transaction amounts before product costs
    format:
      type: currency
      currency_code: USD
      abbreviation: compact
    synonyms:
      - revenue
      - sales
  - name: net_revenue
    expr: SUM(source.total_amount - products.unit_cost * source.quantity)
    comment: Gross sales minus product unit cost times quantity sold
    format:
      type: currency
      currency_code: USD
      abbreviation: compact
    synonyms:
      - net sales
      - gross profit
  - name: margin_pct
    expr: MEASURE(net_revenue) / MEASURE(gross_sales)
    display_name: Margin %
    comment: Net revenue as a share of gross sales
    format:
      type: percentage
      decimal_places:
        type: exact
        places: 2
$$
