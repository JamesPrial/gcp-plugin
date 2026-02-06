---
name: gcp-cloud-sql
description: This skill should be used when the user asks about "Cloud SQL", "AlloyDB", "PostgreSQL on GCP", "MySQL on GCP", "managed database on GCP", "Cloud SQL Auth Proxy", "database connections on GCP", or relational database management in Google Cloud.
version: 0.1.0
---

# Cloud SQL & AlloyDB

## Cloud SQL Overview

Cloud SQL provides managed PostgreSQL, MySQL, and SQL Server instances. Handles patching, backups, replication, and failover.

## Instance Management

```bash
# Create PostgreSQL instance
gcloud sql instances create INSTANCE \
  --database-version=POSTGRES_16 \
  --tier=db-custom-2-8192 \
  --region=REGION \
  --root-password=PASSWORD \
  --storage-size=20GB \
  --storage-type=SSD

# Create MySQL instance
gcloud sql instances create INSTANCE \
  --database-version=MYSQL_8_0 \
  --tier=db-n1-standard-2 \
  --region=REGION

# List instances
gcloud sql instances list

# Describe instance
gcloud sql instances describe INSTANCE

# Delete instance
gcloud sql instances delete INSTANCE

# Restart instance
gcloud sql instances restart INSTANCE
```

### Instance Tiers

| Tier | vCPUs | Memory | Use Case |
|------|-------|--------|----------|
| `db-f1-micro` | Shared | 0.6 GB | Development |
| `db-g1-small` | Shared | 1.7 GB | Development |
| `db-custom-N-M` | N | M MB | Production |
| `db-n1-standard-1` | 1 | 3.75 GB | Small production |
| `db-n1-standard-4` | 4 | 15 GB | Medium production |

## Database and User Management

```bash
# Create database
gcloud sql databases create DB_NAME --instance=INSTANCE

# List databases
gcloud sql databases list --instance=INSTANCE

# Create user
gcloud sql users create USERNAME \
  --instance=INSTANCE \
  --password=PASSWORD

# List users
gcloud sql users list --instance=INSTANCE
```

## Connection Methods

### Cloud SQL Auth Proxy (Recommended)

```bash
# Download proxy
curl -o cloud-sql-proxy https://storage.googleapis.com/cloud-sql-connectors/cloud-sql-proxy/v2.14.3/cloud-sql-proxy.darwin.arm64
chmod +x cloud-sql-proxy

# Run proxy
./cloud-sql-proxy PROJECT:REGION:INSTANCE

# Connect via proxy
psql "host=127.0.0.1 port=5432 user=USERNAME dbname=DB_NAME"
```

### Private IP

```bash
# Create instance with private IP
gcloud sql instances create INSTANCE \
  --database-version=POSTGRES_16 \
  --tier=db-custom-2-8192 \
  --region=REGION \
  --network=VPC_NAME \
  --no-assign-ip
```

### Cloud Run to Cloud SQL

```bash
# Deploy Cloud Run with Cloud SQL connection
gcloud run deploy SERVICE \
  --add-cloudsql-instances=PROJECT:REGION:INSTANCE \
  --set-env-vars INSTANCE_CONNECTION_NAME=PROJECT:REGION:INSTANCE
```

### Serverless Connector Libraries

Use official connector libraries for automatic IAM authentication:
- **Node.js**: `@google-cloud/cloud-sql-connector`
- **Python**: `cloud-sql-python-connector`
- **Go**: `cloud.google.com/go/cloudsqlconn`
- **Java**: `com.google.cloud.sql:cloud-sql-connector-jdbc-sqlserver`

## Backups and Recovery

```bash
# Create on-demand backup
gcloud sql backups create --instance=INSTANCE

# List backups
gcloud sql backups list --instance=INSTANCE

# Restore from backup
gcloud sql backups restore BACKUP_ID --restore-instance=INSTANCE

# Point-in-time recovery
gcloud sql instances clone INSTANCE CLONE_INSTANCE \
  --point-in-time='2024-01-15T10:00:00Z'
```

## AlloyDB

AlloyDB is a PostgreSQL-compatible database with high performance for analytical queries.

```bash
# Create cluster
gcloud alloydb clusters create CLUSTER \
  --region=REGION \
  --password=PASSWORD \
  --network=VPC_NAME

# Create primary instance
gcloud alloydb instances create INSTANCE \
  --cluster=CLUSTER \
  --region=REGION \
  --instance-type=PRIMARY \
  --cpu-count=4
```

For instance configuration details, read `${CLAUDE_PLUGIN_ROOT}/skills/data/cloud-sql/references/instances.md`.
For connection patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/data/cloud-sql/references/connections.md`.
For AlloyDB specifics, read `${CLAUDE_PLUGIN_ROOT}/skills/data/cloud-sql/references/alloydb.md`.
