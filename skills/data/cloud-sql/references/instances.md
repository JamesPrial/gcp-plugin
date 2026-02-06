# Cloud SQL Instances Reference

## Creation Options

```bash
# PostgreSQL with all options
gcloud sql instances create INSTANCE \
  --database-version=POSTGRES_16 \
  --tier=db-custom-4-16384 \
  --region=us-central1 \
  --root-password=PASSWORD \
  --storage-size=50GB \
  --storage-type=SSD \
  --storage-auto-increase \
  --storage-auto-increase-limit=500GB \
  --availability-type=REGIONAL \
  --maintenance-window-day=SUN \
  --maintenance-window-hour=2 \
  --backup-start-time=03:00 \
  --retained-backups-count=14 \
  --enable-point-in-time-recovery \
  --network=VPC_NAME \
  --no-assign-ip \
  --database-flags=max_connections=200,log_min_duration_statement=1000

# MySQL
gcloud sql instances create INSTANCE \
  --database-version=MYSQL_8_0 \
  --tier=db-n1-standard-2 \
  --region=us-central1

# SQL Server
gcloud sql instances create INSTANCE \
  --database-version=SQLSERVER_2019_STANDARD \
  --tier=db-custom-2-8192 \
  --region=us-central1 \
  --root-password=PASSWORD
```

## Database Versions

| Engine | Versions |
|--------|----------|
| PostgreSQL | `POSTGRES_12` through `POSTGRES_16` |
| MySQL | `MYSQL_5_7`, `MYSQL_8_0` |
| SQL Server | `SQLSERVER_2017_*`, `SQLSERVER_2019_*`, `SQLSERVER_2022_*` |

## Instance Configuration

```bash
# Update tier (resize)
gcloud sql instances patch INSTANCE --tier=db-custom-4-16384

# Update storage
gcloud sql instances patch INSTANCE --storage-size=100GB

# Enable high availability
gcloud sql instances patch INSTANCE --availability-type=REGIONAL

# Update database flags
gcloud sql instances patch INSTANCE \
  --database-flags=max_connections=300,log_min_duration_statement=500

# Clear all flags
gcloud sql instances patch INSTANCE --clear-database-flags

# Enable/disable public IP
gcloud sql instances patch INSTANCE --assign-ip
gcloud sql instances patch INSTANCE --no-assign-ip

# Add authorized networks (for public IP)
gcloud sql instances patch INSTANCE \
  --authorized-networks=203.0.113.0/24,198.51.100.0/24
```

## Maintenance

```bash
# Set maintenance window
gcloud sql instances patch INSTANCE \
  --maintenance-window-day=SUN \
  --maintenance-window-hour=2 \
  --maintenance-release-channel=production

# Restart instance
gcloud sql instances restart INSTANCE

# Stop instance (saves costs for dev)
gcloud sql instances patch INSTANCE --activation-policy=NEVER

# Start instance
gcloud sql instances patch INSTANCE --activation-policy=ALWAYS
```

## Read Replicas

```bash
# Create read replica
gcloud sql instances create REPLICA \
  --master-instance-name=INSTANCE \
  --tier=db-custom-2-8192 \
  --region=us-central1

# Promote replica to standalone
gcloud sql instances promote-replica REPLICA

# List replicas
gcloud sql instances list --filter="masterInstanceName:INSTANCE"
```

## SSL/TLS

```bash
# Create SSL certificate
gcloud sql ssl-certs create CERT_NAME CERT_FILE --instance=INSTANCE

# List certificates
gcloud sql ssl-certs list --instance=INSTANCE

# Require SSL
gcloud sql instances patch INSTANCE --require-ssl
```

## Monitoring

```bash
# View recent operations
gcloud sql operations list --instance=INSTANCE

# View instance metrics
gcloud monitoring dashboards list
```

## Cost Tips

- Use `db-f1-micro` or `db-g1-small` for development
- Stop instances when not in use (`--activation-policy=NEVER`)
- Enable storage auto-increase to avoid running out
- Use read replicas for read-heavy workloads
- Choose `db-custom-N-M` for exact sizing
