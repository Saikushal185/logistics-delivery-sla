# Logistics & Delivery SLA Analytics

**Domain:** Ops / Logistics  ·  **Stack:** dbt · DuckDB · Streamlit

## Business question
Are we delivering on time, and where are the bottlenecks and cost drivers?

## Data
E-commerce orders modelled on the **Olist Brazilian E-Commerce** schema (orders + order_items: timestamps, state, freight, distance). Seeded synthetic; swap in the real Olist CSVs unchanged.

## Approach
- dbt staging → marts modelling on DuckDB
- On-time-delivery %, delay vs estimate, undelivered rate per order
- Delivery & freight performance by state + monthly SLA trend
- dbt tests: not_null / unique / accepted_values

## Key findings (from the latest run)


> Numbers are produced by the pipeline itself and written to `reports/`. They
> refresh every time you run it.

## Project structure
- `src/get_data.py — generate Olist-style raw CSVs`
- `models/staging/*.sql — typed, validated sources`
- `models/marts/*.sql — fct_orders, delivery_by_state, monthly_sla`
- `models/marts/schema.yml — dbt data tests`
- `app.py — Streamlit BI layer on the dbt marts`

## Run it
```bash
pip install -r requirements.txt
./run.sh                 # generates data, builds dbt models, runs tests
streamlit run app.py     # interactive dashboard
dbt docs generate && dbt docs serve   # model lineage
```

*Part of a 10-project data-analytics portfolio (analyst + analytics-engineering).*
