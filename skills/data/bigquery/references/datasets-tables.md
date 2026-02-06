# BigQuery Datasets and Tables Reference

## Dataset Management

```bash
# Create with location
bq mk --dataset --location=US --default_table_expiration=86400 PROJECT:DATASET

# Update default expiration
bq update --default_table_expiration=604800 PROJECT:DATASET

# Copy dataset (cross-region)
bq mk --transfer_config \
  --data_source=cross_region_copy \
  --target_dataset=DEST_DATASET \
  --display_name="Copy to EU" \
  --params='{"source_dataset_id":"SOURCE_DATASET","source_project_id":"PROJECT","overwrite_destination_table":"true"}'
```

## Table Creation

### From Schema File

```bash
bq mk --table PROJECT:DATASET.TABLE schema.json
```

schema.json:
```json
[
  {"name": "id", "type": "STRING", "mode": "REQUIRED"},
  {"name": "name", "type": "STRING", "mode": "NULLABLE"},
  {"name": "created_at", "type": "TIMESTAMP", "mode": "REQUIRED"},
  {"name": "tags", "type": "STRING", "mode": "REPEATED"},
  {"name": "address", "type": "RECORD", "mode": "NULLABLE", "fields": [
    {"name": "street", "type": "STRING"},
    {"name": "city", "type": "STRING"},
    {"name": "state", "type": "STRING"}
  ]}
]
```

### From SQL

```sql
CREATE TABLE `project.dataset.table` (
  id STRING NOT NULL,
  name STRING,
  created_at TIMESTAMP NOT NULL,
  tags ARRAY<STRING>,
  address STRUCT<street STRING, city STRING, state STRING>
)
PARTITION BY DATE(created_at)
CLUSTER BY name
OPTIONS(
  expiration_timestamp=TIMESTAMP "2025-12-31 00:00:00 UTC",
  description="User events table"
);
```

### Create As Select (CTAS)

```sql
CREATE TABLE `project.dataset.summary`
PARTITION BY date
CLUSTER BY category
AS SELECT
  DATE(ts) as date,
  category,
  COUNT(*) as count
FROM `project.dataset.source`
GROUP BY 1, 2;
```

## Partitioning

### Time Partitioning

```sql
-- By column
CREATE TABLE t PARTITION BY DATE(ts) AS SELECT ...

-- By ingestion time
CREATE TABLE t PARTITION BY _PARTITIONDATE AS SELECT ...

-- Hourly partitioning
CREATE TABLE t PARTITION BY TIMESTAMP_TRUNC(ts, HOUR) AS SELECT ...

-- Monthly partitioning
CREATE TABLE t PARTITION BY DATE_TRUNC(date_col, MONTH) AS SELECT ...
```

### Integer Range Partitioning

```sql
CREATE TABLE t
PARTITION BY RANGE_BUCKET(user_id, GENERATE_ARRAY(0, 1000000, 1000))
AS SELECT ...
```

### Require Partition Filter

```sql
CREATE TABLE t
PARTITION BY DATE(ts)
OPTIONS(require_partition_filter=true)
AS SELECT ...
```

## Clustering

```sql
-- Up to 4 clustering columns
CREATE TABLE t
PARTITION BY DATE(ts)
CLUSTER BY user_id, event_type, country
AS SELECT ...
```

**Best practices:**
- Order clustering columns by filter frequency (most filtered first)
- Works best with high-cardinality columns
- Automatically re-clusters on data modifications

## External Tables

```sql
-- Query files directly in GCS
CREATE EXTERNAL TABLE `project.dataset.external_csv`
OPTIONS (
  format = 'CSV',
  uris = ['gs://bucket/path/*.csv'],
  skip_leading_rows = 1
);

-- Parquet external table
CREATE EXTERNAL TABLE `project.dataset.external_parquet`
OPTIONS (
  format = 'PARQUET',
  uris = ['gs://bucket/path/*.parquet']
);

-- BigLake table (with access control)
CREATE EXTERNAL TABLE `project.dataset.biglake_table`
WITH CONNECTION `project.region.connection_id`
OPTIONS (
  format = 'PARQUET',
  uris = ['gs://bucket/path/*']
);
```

## Table Operations

```bash
# Copy table
bq cp SOURCE_TABLE DEST_TABLE

# Copy across projects
bq cp PROJECT1:DATASET.TABLE PROJECT2:DATASET.TABLE

# Table snapshot
bq cp --snapshot PROJECT:DATASET.TABLE@-3600000 PROJECT:DATASET.SNAPSHOT

# Export to GCS
bq extract --destination_format=PARQUET PROJECT:DATASET.TABLE gs://BUCKET/export/*.parquet

# Update table schema (add column)
bq update PROJECT:DATASET.TABLE new_schema.json

# Set expiration
bq update --expiration=86400 PROJECT:DATASET.TABLE
```

## Views

```sql
-- Standard view
CREATE VIEW `project.dataset.active_users` AS
SELECT * FROM `project.dataset.users` WHERE status = 'active';

-- Authorized view (cross-dataset access)
-- Grant the view's dataset access to the source dataset
bq update --set_label authorized_view_dataset:true PROJECT:DATASET
```
