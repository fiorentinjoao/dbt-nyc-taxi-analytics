# dbt NYC Taxi Analytics

dbt project analyzing NYC Taxi trip data using DuckDB. Runs 100% locally — no cloud account or external database needed.

## What This Project Does

Transforms raw NYC Taxi trip data through a multi-layer dbt pipeline and produces analytics-ready tables for revenue, performance, and demand analysis.

## Architecture

```
seeds/              ← Static reference data (taxi zones)
      │
      ▼
models/staging/     ← Clean raw data (views)
      │
      ▼
models/intermediate/ ← Business logic, unified trips (views)
      │
      ▼
models/marts/       ← Analytics-ready tables
  ├── dim_taxi_zones
  ├── fct_trips
  └── agg_daily_revenue
```

## Stack

- **dbt Core 1.8** with DuckDB adapter
- **DuckDB** — runs in a local file, no server needed
- **GitHub Actions** for CI (dbt run + dbt test on every push)

## Prerequisites

```bash
python >= 3.11
pip install dbt-core dbt-duckdb
```

## Getting Started

### 1. Clone and install

```bash
git clone https://github.com/your-username/dbt-nyc-taxi-analytics
cd dbt-nyc-taxi-analytics
pip install -r requirements.txt
dbt deps
```

### 2. Load source data

Download NYC Taxi parquet files and register them in DuckDB:

```bash
# Example: download Jan 2024 yellow taxi data
curl -O https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-01.parquet
```

Then in a DuckDB session:
```sql
CREATE TABLE raw.yellow_tripdata AS SELECT * FROM 'yellow_tripdata_2024-01.parquet';
```

### 3. Run the pipeline

```bash
dbt seed          # Load taxi_zones reference data
dbt run           # Build all models
dbt test          # Run data quality tests
dbt docs generate # Generate docs
dbt docs serve    # Open docs in browser (http://localhost:8080)
```

## Models

| Model | Type | Description |
|-------|------|-------------|
| `stg_yellow_taxi` | view | Cleaned yellow taxi trips |
| `stg_green_taxi` | view | Cleaned green taxi trips |
| `int_trips_unified` | view | Yellow + green unified with derived metrics |
| `dim_taxi_zones` | table | NYC taxi zone reference |
| `fct_trips` | table | One row per trip with full context |
| `agg_daily_revenue` | table | Daily revenue aggregated by taxi type and borough |

## Tests

- `assert_positive_fare.sql` — fare_amount must always be > 0
- `assert_valid_trip_duration.sql` — duration must be 1–180 minutes
- Schema tests: not_null, unique, accepted_values on staging models
