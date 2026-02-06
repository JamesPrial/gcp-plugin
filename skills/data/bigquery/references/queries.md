# BigQuery Query Patterns Reference

## Window Functions

```sql
-- Row number
SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY created_at DESC) as rn
FROM events

-- Running total
SELECT *, SUM(amount) OVER (ORDER BY date ROWS UNBOUNDED PRECEDING) as running_total
FROM transactions

-- Moving average
SELECT *, AVG(value) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as moving_avg_7d
FROM metrics

-- Lag/Lead
SELECT *, LAG(value) OVER (ORDER BY date) as prev_value,
  value - LAG(value) OVER (ORDER BY date) as change
FROM metrics

-- Percentile
SELECT *, PERCENTILE_CONT(value, 0.95) OVER () as p95
FROM latency_data
```

## Common Table Expressions (CTEs)

```sql
WITH daily_stats AS (
  SELECT DATE(created_at) as day, COUNT(*) as count
  FROM events
  GROUP BY 1
),
weekly_avg AS (
  SELECT AVG(count) as avg_count FROM daily_stats
)
SELECT d.*, w.avg_count
FROM daily_stats d
CROSS JOIN weekly_avg w
WHERE d.count > w.avg_count
```

## Array and Struct Operations

```sql
-- Unnest arrays
SELECT user_id, tag
FROM users, UNNEST(tags) as tag

-- Array aggregation
SELECT user_id, ARRAY_AGG(DISTINCT product_id) as products
FROM orders
GROUP BY user_id

-- Struct access
SELECT address.city, address.state
FROM users

-- Create struct
SELECT STRUCT(first_name, last_name) as name FROM users
```

## JSON Functions

```sql
-- Extract from JSON string
SELECT JSON_EXTRACT_SCALAR(payload, '$.user.name') as name
FROM events

-- Query JSON column (JSON type)
SELECT json_col.user.name
FROM events
```

## Date and Time

```sql
-- Date arithmetic
SELECT DATE_ADD(CURRENT_DATE(), INTERVAL 7 DAY)
SELECT DATE_DIFF(end_date, start_date, DAY) as days_between
SELECT DATE_TRUNC(created_at, MONTH) as month

-- Timestamp
SELECT TIMESTAMP_DIFF(end_time, start_time, SECOND) as duration_sec
SELECT FORMAT_TIMESTAMP('%Y-%m-%d %H:%M', ts, 'America/New_York')

-- Generate date series
SELECT date FROM UNNEST(GENERATE_DATE_ARRAY('2024-01-01', CURRENT_DATE())) as date
```

## User-Defined Functions (UDFs)

```sql
-- Temporary UDF
CREATE TEMP FUNCTION normalize_email(email STRING)
RETURNS STRING
AS (LOWER(TRIM(email)));

SELECT normalize_email(email) FROM users;

-- JavaScript UDF
CREATE TEMP FUNCTION parse_ua(ua STRING)
RETURNS STRING
LANGUAGE js AS """
  return ua.split('/')[0];
""";
```

## Scripting

```sql
DECLARE threshold INT64 DEFAULT 100;

FOR record IN (SELECT DISTINCT category FROM products) DO
  INSERT INTO category_stats
  SELECT record.category, COUNT(*), AVG(price)
  FROM products WHERE category = record.category
  GROUP BY 1;
END FOR;
```

## Scheduled Queries

```bash
bq query --schedule="every 24 hours" \
  --display_name="Daily aggregation" \
  --destination_table=PROJECT:DATASET.daily_stats \
  --use_legacy_sql=false \
  'SELECT DATE(created_at) as day, COUNT(*) as count FROM events GROUP BY 1'
```

## Materialized Views

```sql
CREATE MATERIALIZED VIEW `project.dataset.mv_daily_stats`
PARTITION BY day
CLUSTER BY category
AS SELECT
  DATE(created_at) as day,
  category,
  COUNT(*) as event_count,
  SUM(value) as total_value
FROM `project.dataset.events`
GROUP BY 1, 2;
```
