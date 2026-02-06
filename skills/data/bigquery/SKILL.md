---
name: gcp-bigquery
description: This skill should be used when the user asks about "BigQuery", "bq CLI", "BigQuery queries", "data warehouse", "BigQuery costs", "partitioning", "clustering", "scheduled queries", "BigQuery ML", or analytical SQL workloads on Google Cloud.
version: 0.1.0
---

# BigQuery

## Overview

BigQuery is a serverless, petabyte-scale data warehouse. Pay per query (on-demand) or via flat-rate slot reservations.

## Dataset and Table Management

```bash
# Create dataset
bq mk --dataset --location=US PROJECT:DATASET

# Create table from schema
bq mk --table PROJECT:DATASET.TABLE schema.json

# Create table from query
bq query --destination_table=PROJECT:DATASET.TABLE \
  --use_legacy_sql=false 'SELECT * FROM source'

# List datasets
bq ls --project_id=PROJECT

# List tables
bq ls PROJECT:DATASET

# Describe table
bq show PROJECT:DATASET.TABLE

# Delete table
bq rm -t PROJECT:DATASET.TABLE

# Delete dataset (and all tables)
bq rm -r -d PROJECT:DATASET
```

## Running Queries

```bash
# Run a query
bq query --use_legacy_sql=false 'SELECT * FROM `PROJECT.DATASET.TABLE` LIMIT 10'

# Dry run (estimate cost without executing)
bq query --use_legacy_sql=false --dry_run 'SELECT * FROM `PROJECT.DATASET.TABLE`'

# Save results to table
bq query --destination_table=PROJECT:DATASET.RESULT \
  --use_legacy_sql=false 'SELECT ...'

# Query with parameters
bq query --use_legacy_sql=false \
  --parameter='name::John' \
  'SELECT * FROM `dataset.table` WHERE name = @name'

# Output as JSON
bq query --use_legacy_sql=false --format=json 'SELECT ...'
```

## Partitioning and Clustering

### Time Partitioning

```sql
CREATE TABLE `project.dataset.events`
PARTITION BY DATE(event_timestamp)
CLUSTER BY user_id, event_type
AS SELECT * FROM source;
```

### Integer Range Partitioning

```sql
CREATE TABLE `project.dataset.users`
PARTITION BY RANGE_BUCKET(user_id, GENERATE_ARRAY(0, 1000000, 1000))
AS SELECT * FROM source;
```

**Benefits:**
- Partitioning reduces data scanned (lower cost)
- Clustering sorts data within partitions (faster queries)
- Always filter on partition column in WHERE clause

## Loading Data

```bash
# Load from CSV
bq load --source_format=CSV --autodetect \
  PROJECT:DATASET.TABLE gs://BUCKET/data.csv

# Load from JSON
bq load --source_format=NEWLINE_DELIMITED_JSON --autodetect \
  PROJECT:DATASET.TABLE gs://BUCKET/data.json

# Load from Parquet
bq load --source_format=PARQUET \
  PROJECT:DATASET.TABLE gs://BUCKET/data.parquet

# Load from local file
bq load --source_format=CSV --autodetect \
  PROJECT:DATASET.TABLE ./local_data.csv
```

## Cost Optimization

1. **Use `--dry_run`** to estimate query cost before running
2. **Partition tables** by date or integer range
3. **Cluster tables** on frequently filtered columns
4. **SELECT only needed columns** (columnar storage = column-level billing)
5. **Use materialized views** for repeated queries
6. **Set query cost limits** with `maximum_bytes_billed`
7. **Use BI Engine** for sub-second dashboard queries

For detailed cost optimization, read `${CLAUDE_PLUGIN_ROOT}/skills/data/bigquery/references/cost-optimization.md`.
For query patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/data/bigquery/references/queries.md`.
For schema design, read `${CLAUDE_PLUGIN_ROOT}/skills/data/bigquery/references/datasets-tables.md`.
