# 🛒 Retail Analytics Pipeline

> An end-to-end analytics engineering project built with **dbt Core**, **PostgreSQL**, and **Python** — covering data ingestion, dimensional modelling, transformation, testing, and documentation.

---

## 📌 Project Overview

This project simulates a real-world analytics engineering engagement for a multi-channel retail business (e-commerce, physical stores, and promotional channels). The goal was to replace manual SQL processes and siloed reports with a clean, tested, and well-documented transformation pipeline.

**The pipeline takes 7 raw CSV tables through 5 transformation layers**, producing business-ready mart models that power 12 KPIs — from revenue and gross margin to customer lifetime value and cart abandonment.

---

## 🧰 Tech Stack

| Tool | Role |
|---|---|
| **PostgreSQL** | Raw data storage and query engine |
| **dbt Core 1.x** | Transformation, testing, and documentation |
| **dbt-utils** | `generate_surrogate_key`, `date_spine` macros |
| **Python + Faker** | Synthetic dataset generation (38,627 rows) |
| **SQL** | Profiling, custom tests, and validation queries |

---

## 📐 Architecture

The pipeline follows a strict **5-layer DAG** — each layer depends only on the layer above it, producing clean lineage in dbt Docs.

```
raw (PostgreSQL)
  └── staging          → type casting, NULL handling, derived columns        [view]
        └── intermediate → enrich order items with product cost              [view]
              └── dimensions → surrogate keys, SCD stubs, calendar spine     [table]
                    └── facts → incremental order + line-item fact tables    [incremental]
                          └── marts → pre-aggregated KPI surfaces            [view]
```

### Star Schema

```
                    dim_date
                       │
dim_customer ──── fct_orders ──── dim_store
                       │
               fct_order_items
                       │
                  dim_product
                       │
              dim_payment_method
```

Two fact tables with distinct grains:
- **`fct_orders`** — one row per order (header-level KPIs: revenue, AOV, channel, promo)
- **`fct_order_items`** — one row per product line (product-level KPIs: margin, units sold, basket size)

---

## 📁 Project Structure

```
retail_dbt/
├── dbt_project.yml
├── packages.yml
├── macros/
│   └── generate_schema_name.sql     # clean schema names in dev + prod
├── models/
│   ├── staging/
│   │   ├── sources.yml              # all 7 raw source declarations
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   ├── stg_stores.sql
│   │   ├── stg_orders.sql
│   │   ├── stg_order_items.sql
│   │   ├── stg_payments.sql
│   │   ├── stg_web_activity.sql
│   │   └── stg_schema.yml
│   ├── intermediate/
│   │   └── int_order_items_enriched.sql
│   ├── dimensions/
│   │   ├── dim_customer.sql
│   │   ├── dim_product.sql
│   │   ├── dim_store.sql
│   │   ├── dim_date.sql
│   │   ├── dim_payment_method.sql
│   │   └── dim_schema.yml
│   ├── facts/
│   │   ├── fct_orders.sql
│   │   ├── fct_order_items.sql
│   │   └── fct_schema.yml
│   └── marts/
│       ├── mart_revenue.sql
│       ├── mart_customer_performance.sql
│       └── mart_schema.yml
└── tests/
    ├── assert_unit_price_exceeds_cost.sql
    ├── assert_order_total_is_positive.sql
    ├── assert_payment_not_before_order.sql
    ├── assert_order_item_quantity_positive.sql
    ├── assert_gross_profit_reasonable.sql
    └── assert_fct_orders_no_missing_dates.sql
```

---

## 🔄 Model Reference

### Staging (7 models — `view`)

| Model | Key transformations |
|---|---|
| `stg_customers` | TEXT → TIMESTAMP/DATE casts · `full_name` concat · `age_at_registration` derived · `is_invalid_email` flag |
| `stg_products` | TEXT → NUMERIC casts · `gross_margin_pct` derived |
| `stg_stores` | Minimal casting · country uppercased |
| `stg_orders` | Amount casts · NULL `promo_code` coalesced to `'NO_PROMO'` · `order_date_day` extracted |
| `stg_order_items` | Quantity and price casts |
| `stg_payments` | Timestamp + amount casts · currency standardised |
| `stg_web_activity` | Timestamp cast · `is_guest_session` derived · NULL referrer coalesced to `'direct'` |

### Intermediate (1 model — `view`)

| Model | Purpose |
|---|---|
| `int_order_items_enriched` | Joins `stg_order_items` ← `stg_products.unit_cost` to compute `gross_profit` at line-item level before the fact layer |

### Dimensions (5 models — `table`)

| Model | SCD Type | Notes |
|---|---|---|
| `dim_customer` | Type 2 (stubs) | Surrogate key · `valid_from / valid_to / is_current` columns ready for snapshot promotion |
| `dim_product` | Type 2 (stubs) | Surrogate key · `gross_margin_pct` stored for BI convenience |
| `dim_store` | Type 1 | Surrogate key · overwrites on change |
| `dim_date` | Static | `date_spine` 2022–2025 · integer `YYYYMMDD` key · `is_weekend` flag |
| `dim_payment_method` | Static | Distinct payment methods · `payment_category` grouping (card / digital_wallet / bank / cash) |

### Facts (2 models — `incremental`)

| Model | Grain | Incremental strategy |
|---|---|---|
| `fct_orders` | One row per order | `delete+insert` on `order_date` — handles status updates (e.g. completed → returned) |
| `fct_order_items` | One row per product line within an order | Inherits date filter from `fct_orders` |

### Marts (2 models — `view`)

| Model | KPIs available |
|---|---|
| `mart_revenue` | Total revenue · Order count · AOV · Gross margin % · Units sold · Return rate · Discount rate — sliced by date / channel / store / category |
| `mart_customer_performance` | Customer LTV · AOV · Total orders · Basket size · Order tenure · Promo usage rate |

---

## 📊 Supported KPIs

| KPI | Calculation | Source |
|---|---|---|
| Total Revenue | `SUM(line_total)` — completed orders | `fct_order_items` |
| Order Count | `COUNT(DISTINCT order_key)` | `fct_orders` |
| Average Order Value | Total Revenue ÷ Order Count | `fct_orders` |
| Gross Margin % | `SUM(gross_profit) / SUM(line_total) × 100` | `fct_order_items` |
| Units Sold | `SUM(quantity)` | `fct_order_items` |
| Return Rate | `COUNT(status=returned) / COUNT(*) × 100` | `fct_orders` |
| Discount Rate | `SUM(discount_amount) / SUM(subtotal) × 100` | `fct_orders` |
| Promo Redemption Rate | `COUNT(promo≠NO_PROMO) / COUNT(*) × 100` | `fct_orders` |
| Payment Failure Rate | `COUNT(status=failed) / COUNT(*) × 100` | `fct_orders` |
| Customer LTV | `SUM(total_amount)` per customer | `fct_orders` |
| Basket Size | `AVG(item_count)` per order | `fct_orders` |
| Order Tenure | `MAX(order_date) - MIN(order_date)` per customer | `fct_orders` |

---

## ✅ Testing

**208 tests total** across all 5 layers.

| Test type | Count | What it enforces |
|---|---|---|
| `not_null` | 29 | Required columns are always populated — prevents silent NULL aggregation errors |
| `unique` | 23 | PKs and NKs have no duplicates — prevents row multiplication on joins |
| `accepted_values` | 16 | Categorical columns contain only expected values — catches new source values early |
| `relationships` | 13 | Every FK resolves to a referenced row — prevents orphan records in reports |
| Custom SQL | 6 | Business rule enforcement (see below) |

### Custom SQL Tests

| Test | Rule enforced |
|---|---|
| `assert_unit_price_exceeds_cost` | Every active product must have `unit_price > unit_cost` |
| `assert_order_total_is_positive` | All `total_amount` values must be `> 0` |
| `assert_payment_not_before_order` | `payment_date` must not precede its `order_date` |
| `assert_order_item_quantity_positive` | All `quantity` values must be `>= 1` |
| `assert_gross_profit_reasonable` | `gross_profit` must not fall below `-10%` of `line_total` |
| `assert_fct_orders_no_missing_dates` | Every order must resolve to a `dim_date` row (no NULL date keys) |

---

## 🚀 Getting Started

### Prerequisites

- PostgreSQL 13+ running locally
- Python 3.8+
- dbt Core (`pip install dbt-postgres`)

### 1 — Generate synthetic data

```bash
pip install faker
python generate_data.py
# Produces 7 CSVs: customers, products, stores, orders, order_items, payments, web_activity
```

### 2 — Load CSVs into PostgreSQL

```sql
-- Edit the path in 01_load_raw_tables.sql, then run:
psql -U postgres -d retail_db -f 01_load_raw_tables.sql
```

### 3 — Configure dbt profile

Create or edit `~/.dbt/profiles.yml`:

```yaml
retail_dbt:
  target: dev
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: your_username
      password: your_password
      dbname: retail_db
      schema: raw
      threads: 4
```

### 4 — Install dbt packages

```bash
cd retail_dbt
dbt deps
```

### 5 — Test the connection

```bash
dbt debug
# All checks should show [OK]
```

### 6 — Build the full pipeline

```bash
dbt build          # runs all 17 models + 208 tests in dependency order
```

Or run layers individually:

```bash
dbt run --select staging
dbt run --select dimensions
dbt run --select facts
dbt run --select marts
```

### 7 — Explore the lineage

```bash
dbt docs generate
dbt docs serve
# Open http://localhost:8080 → Lineage tab
```

---

## 🗂️ Dataset

Synthetic data generated with Python's `Faker` library. Intentional data quality issues are baked in to make profiling and staging logic meaningful:

| Issue | Table | Scale | Handling |
|---|---|---|---|
| Invalid email format (missing `@`) | `customers` | ~10 rows | `is_invalid_email` flag in staging — rows kept |
| NULL phone numbers | `customers` | ~3% | Documented as nullable — no action |
| NULL `promo_code` | `orders` | ~65% | Coalesced to `'NO_PROMO'` in staging |
| NULL `customer_id` (guest sessions) | `web_activity` | ~30% | `is_guest_session = TRUE` flag derived |
| NULL `duration_seconds` | `web_activity` | ~5% | Coalesced to `0` in staging |
| Inactive products in order history | `products` | ~10% | Retained in `dim_product`, `is_active = FALSE` |

---

## 🔭 Possible Extensions

- **dbt Snapshots** — activate full SCD Type 2 on `dim_customer` and `dim_product` to track segment and price changes over time
- **Holiday seed** — add `seeds/holidays.csv` to populate `dim_date.is_holiday` for seasonality analysis
- **Web funnel mart** — build `mart_web_funnel` from `stg_web_activity` for session-level conversion analysis
- **Exposures** — document which BI dashboards consume which mart models to complete the full lineage graph
- **CI/CD** — add a GitHub Actions workflow running `dbt build --fail-fast` on every pull request
- **Orchestration** — wrap `dbt run + dbt test` in an Airflow or Prefect DAG for scheduled daily incremental loads

---

## 📄 License

MIT
