# BigQuery Cost Optimization Reference

## Pricing Models

### On-Demand (Default)
- $6.25 per TB processed (US multi-region)
- First 1 TB/month free
- Pay per query, based on bytes scanned

### Editions (Flat-Rate)
- Standard: $0.04/slot-hour
- Enterprise: $0.06/slot-hour
- Enterprise Plus: $0.10/slot-hour
- Autoscaling available
- Predictable costs for heavy usage

## Estimating Query Cost

```bash
# Dry run - shows bytes processed without executing
bq query --use_legacy_sql=false --dry_run \
  'SELECT * FROM `project.dataset.table` WHERE date = "2024-01-01"'

# In SQL
SELECT * FROM `project.dataset.table`
-- Check "This query will process X bytes" in console
```

### Cost Formula (On-Demand)
```
Cost = (Bytes Processed / 1TB) * $6.25
```

## Query Optimization

### SELECT Only Needed Columns

```sql
-- BAD: scans all columns
SELECT * FROM `project.dataset.events`

-- GOOD: scans only needed columns
SELECT user_id, event_type, created_at FROM `project.dataset.events`
```

### Use Partition Filters

```sql
-- BAD: full table scan
SELECT * FROM `project.dataset.events` WHERE user_id = '123'

-- GOOD: partition pruning
SELECT * FROM `project.dataset.events`
WHERE DATE(created_at) = '2024-01-01' AND user_id = '123'
```

### Use Clustering

```sql
-- Clustering reduces bytes scanned for filtered queries
CREATE TABLE events
PARTITION BY DATE(created_at)
CLUSTER BY user_id, event_type
```

### Limit Bytes Billed

```bash
# Set maximum bytes billed per query
bq query --use_legacy_sql=false --maximum_bytes_billed=1000000000 \
  'SELECT ...'
```

```sql
-- In SQL with options
SET @@query.maximum_bytes_billed = 1073741824;  -- 1 GB
SELECT * FROM table;
```

## Storage Optimization

### Partitioning Benefits

| Strategy | Cost Reduction |
|----------|---------------|
| No partitioning | Full scan every query |
| Daily partitioning | ~1/365 of data scanned |
| Monthly partitioning | ~1/12 of data scanned |

### Table Expiration

```bash
# Set table expiration
bq update --expiration=2592000 PROJECT:DATASET.TABLE  # 30 days

# Set dataset default expiration
bq update --default_table_expiration=7776000 PROJECT:DATASET  # 90 days

# Set partition expiration
ALTER TABLE `project.dataset.table`
SET OPTIONS(partition_expiration_days=90);
```

### Long-Term Storage

Tables not modified for 90 days automatically get ~50% storage discount.

## Materialized Views

```sql
-- Avoid repeated expensive queries
CREATE MATERIALIZED VIEW `project.dataset.daily_summary`
PARTITION BY date
AS SELECT
  DATE(ts) as date,
  COUNT(*) as events,
  COUNT(DISTINCT user_id) as users
FROM `project.dataset.events`
GROUP BY 1;
```

Benefits:
- Automatic refresh on source changes
- Query optimizer rewrites queries to use MVs
- Reduced compute costs for repeated patterns

## BI Engine

Reserve memory for sub-second query performance on dashboards:

```bash
gcloud bq reservations create \
  --location=US \
  --size-kb=1048576 \
  --edition=STANDARD
```

## Cost Monitoring

```bash
# View query history with costs
SELECT
  user_email,
  query,
  total_bytes_processed,
  total_bytes_processed / POW(10, 12) * 6.25 as estimated_cost_usd,
  creation_time
FROM `region-us`.INFORMATION_SCHEMA.JOBS_BY_PROJECT
WHERE creation_time > TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 7 DAY)
ORDER BY total_bytes_processed DESC
LIMIT 20;
```

## Cost Control Checklist

1. Enable `require_partition_filter` on large tables
2. Set `maximum_bytes_billed` on queries
3. Use materialized views for repeated queries
4. Set table/partition expiration for transient data
5. Monitor with INFORMATION_SCHEMA.JOBS
6. Use BI Engine for dashboard queries
7. Consider Editions for heavy usage (>$10K/month)
8. Avoid `SELECT *` - select only needed columns
