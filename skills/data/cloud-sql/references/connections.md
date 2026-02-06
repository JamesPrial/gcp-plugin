# Cloud SQL Connection Methods Reference

## Cloud SQL Auth Proxy (Recommended)

### Installation

```bash
# macOS (Apple Silicon)
curl -o cloud-sql-proxy https://storage.googleapis.com/cloud-sql-connectors/cloud-sql-proxy/v2.14.3/cloud-sql-proxy.darwin.arm64

# macOS (Intel)
curl -o cloud-sql-proxy https://storage.googleapis.com/cloud-sql-connectors/cloud-sql-proxy/v2.14.3/cloud-sql-proxy.darwin.amd64

# Linux
curl -o cloud-sql-proxy https://storage.googleapis.com/cloud-sql-connectors/cloud-sql-proxy/v2.14.3/cloud-sql-proxy.linux.amd64

chmod +x cloud-sql-proxy
```

### Usage

```bash
# Connect to one instance
./cloud-sql-proxy PROJECT:REGION:INSTANCE

# Custom port
./cloud-sql-proxy PROJECT:REGION:INSTANCE --port=5433

# Multiple instances
./cloud-sql-proxy PROJECT:REGION:INSTANCE1 PROJECT:REGION:INSTANCE2

# Using Unix sockets
./cloud-sql-proxy --unix-socket=/tmp PROJECT:REGION:INSTANCE

# With impersonation
./cloud-sql-proxy --impersonate-service-account=SA_EMAIL PROJECT:REGION:INSTANCE
```

### Docker

```bash
docker run -d \
  -v /path/to/key.json:/config \
  -p 5432:5432 \
  gcr.io/cloud-sql-connectors/cloud-sql-proxy:2.14.3 \
  --credentials-file=/config \
  PROJECT:REGION:INSTANCE
```

## Private IP

### Setup

```bash
# Enable private services access
gcloud compute addresses create google-managed-services-VPC \
  --global --purpose=VPC_PEERING \
  --prefix-length=16 --network=VPC

gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges=google-managed-services-VPC \
  --network=VPC

# Create instance with private IP only
gcloud sql instances create INSTANCE \
  --network=VPC \
  --no-assign-ip \
  --database-version=POSTGRES_16 \
  --tier=db-custom-2-8192 \
  --region=REGION
```

### Connecting

```bash
# From a VM in the same VPC
psql "host=PRIVATE_IP port=5432 dbname=DB user=USER"

# From Cloud Run (via serverless VPC connector)
gcloud run deploy SERVICE \
  --vpc-connector=CONNECTOR \
  --set-env-vars DB_HOST=PRIVATE_IP
```

## Cloud Run Integration

### Using Cloud SQL Connector

```bash
gcloud run deploy SERVICE \
  --add-cloudsql-instances=PROJECT:REGION:INSTANCE \
  --set-env-vars INSTANCE_CONNECTION_NAME=PROJECT:REGION:INSTANCE
```

### Node.js with Connector

```javascript
const { Connector } = require('@google-cloud/cloud-sql-connector');
const { Pool } = require('pg');

const connector = new Connector();
const clientOpts = await connector.getOptions({
  instanceConnectionName: 'PROJECT:REGION:INSTANCE',
  ipType: 'PUBLIC', // or 'PRIVATE'
});

const pool = new Pool({
  ...clientOpts,
  user: 'USER',
  password: 'PASSWORD',
  database: 'DB',
});
```

### Python with Connector

```python
from google.cloud.sql.connector import Connector
import pg8000

connector = Connector()

def getconn():
    return connector.connect(
        "PROJECT:REGION:INSTANCE",
        "pg8000",
        user="USER",
        password="PASSWORD",
        db="DB",
    )

import sqlalchemy
pool = sqlalchemy.create_engine("postgresql+pg8000://", creator=getconn)
```

## Cloud Functions Integration

```bash
gcloud functions deploy FUNCTION \
  --gen2 \
  --vpc-connector=CONNECTOR \
  --set-env-vars DB_HOST=PRIVATE_IP,DB_USER=user,DB_NAME=db \
  --set-secrets DB_PASS=db-password:latest
```

## GKE Integration

### Using Cloud SQL Auth Proxy Sidecar

```yaml
apiVersion: apps/v1
kind: Deployment
spec:
  template:
    spec:
      serviceAccountName: KSA_NAME  # With Workload Identity
      containers:
        - name: app
          image: APP_IMAGE
          env:
            - name: DB_HOST
              value: "127.0.0.1"

        - name: cloud-sql-proxy
          image: gcr.io/cloud-sql-connectors/cloud-sql-proxy:2.14.3
          args:
            - "--structured-logs"
            - "PROJECT:REGION:INSTANCE"
          securityContext:
            runAsNonRoot: true
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
```

### Using Workload Identity

```bash
# Create Kubernetes service account
kubectl create serviceaccount KSA_NAME

# Bind to GCP service account
gcloud iam service-accounts add-iam-policy-binding GSA_EMAIL \
  --role roles/iam.workloadIdentityUser \
  --member "serviceAccount:PROJECT.svc.id.goog[NAMESPACE/KSA_NAME]"

kubectl annotate serviceaccount KSA_NAME \
  iam.gke.io/gcp-service-account=GSA_EMAIL
```

## Connection Pooling

For serverless environments (Cloud Run, Cloud Functions), use connection pooling:

- **PgBouncer**: External connection pooler for PostgreSQL
- **Connector libraries**: Built-in pooling support
- **Cloud SQL recommends**: Use connector libraries with built-in connection management
