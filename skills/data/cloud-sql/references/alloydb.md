# AlloyDB Reference

## Overview

AlloyDB is a PostgreSQL-compatible managed database designed for demanding workloads. Up to 4x faster than standard PostgreSQL for transactional workloads and up to 100x faster for analytical queries.

## Cluster Management

```bash
# Create cluster
gcloud alloydb clusters create CLUSTER \
  --region=REGION \
  --password=PASSWORD \
  --network=VPC_NAME \
  --allocated-ip-range-name=RANGE_NAME

# List clusters
gcloud alloydb clusters list --region=REGION

# Describe cluster
gcloud alloydb clusters describe CLUSTER --region=REGION

# Delete cluster
gcloud alloydb clusters delete CLUSTER --region=REGION --force
```

## Instance Management

```bash
# Create primary instance
gcloud alloydb instances create PRIMARY_INSTANCE \
  --cluster=CLUSTER \
  --region=REGION \
  --instance-type=PRIMARY \
  --cpu-count=4 \
  --database-flags=max_connections=200

# Create read pool instance
gcloud alloydb instances create READ_POOL \
  --cluster=CLUSTER \
  --region=REGION \
  --instance-type=READ_POOL \
  --cpu-count=2 \
  --read-pool-node-count=2

# List instances
gcloud alloydb instances list --cluster=CLUSTER --region=REGION

# Update instance
gcloud alloydb instances update INSTANCE \
  --cluster=CLUSTER \
  --region=REGION \
  --cpu-count=8

# Restart instance
gcloud alloydb instances restart INSTANCE \
  --cluster=CLUSTER \
  --region=REGION
```

## Connection

AlloyDB only supports private IP connections.

```bash
# Get connection info
gcloud alloydb instances describe INSTANCE \
  --cluster=CLUSTER \
  --region=REGION \
  --format="value(ipAddress)"

# Connect using AlloyDB Auth Proxy
./alloydb-auth-proxy PROJECT:REGION:CLUSTER:INSTANCE

# Connect from psql (via proxy or within VPC)
psql "host=127.0.0.1 port=5432 user=postgres dbname=DB"
```

### AlloyDB Auth Proxy

```bash
# Download
curl -o alloydb-auth-proxy https://storage.googleapis.com/alloydb-auth-proxy/v1.12.2/alloydb-auth-proxy.darwin.arm64
chmod +x alloydb-auth-proxy

# Run
./alloydb-auth-proxy PROJECT:REGION:CLUSTER:INSTANCE --port=5432
```

## Key Features

### Columnar Engine

Automatically accelerates analytical queries by storing hot data in columnar format:

```sql
-- Enable columnar engine on a table
SELECT google_columnar_engine_add('schema.table');

-- Check columnar engine status
SELECT * FROM google_columnar_engine_status();

-- Recommend columns for columnar engine
SELECT * FROM google_columnar_engine_recommend();
```

### Adaptive Autovacuum

AlloyDB automatically manages vacuum operations, reducing maintenance overhead compared to standard PostgreSQL.

### Automated Backups

```bash
# Create on-demand backup
gcloud alloydb backups create BACKUP \
  --cluster=CLUSTER \
  --region=REGION

# List backups
gcloud alloydb backups list --region=REGION

# Restore from backup
gcloud alloydb clusters restore CLUSTER \
  --backup=BACKUP \
  --region=REGION \
  --network=VPC_NAME
```

## AlloyDB vs Cloud SQL

| Feature | AlloyDB | Cloud SQL PostgreSQL |
|---------|---------|---------------------|
| Performance | Up to 4x faster | Standard PostgreSQL |
| Analytics | Columnar engine (100x) | Standard |
| Availability | 99.99% SLA | 99.95% SLA |
| Storage | Disaggregated | Attached disk |
| Networking | Private IP only | Public or private IP |
| Price | Higher | Lower |
| Min config | 2 vCPUs | db-f1-micro |

## When to Choose AlloyDB

- High-performance transactional workloads
- Mixed transactional and analytical (HTAP)
- Need 99.99% availability SLA
- Large PostgreSQL deployments
- Workloads that benefit from columnar engine
