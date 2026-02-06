# Cloud Run Reference

## Deployment Options

### From Source (Buildpacks)

```bash
gcloud run deploy SERVICE \
  --source . \
  --region REGION
```

Automatically detects language, builds using Cloud Build with Buildpacks, and deploys.

### From Container Image

```bash
gcloud run deploy SERVICE \
  --image REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG \
  --region REGION
```

### From YAML Service Specification

```bash
gcloud run services replace service.yaml --region REGION
```

## Service Configuration Flags

### Resources

```bash
--memory 256Mi          # Memory limit (128Mi to 32Gi)
--cpu 1                 # CPU limit (1, 2, 4, 6, 8)
--cpu-boost             # Extra CPU during startup
```

### Scaling

```bash
--min-instances 0       # Scale to zero (default)
--max-instances 100     # Maximum instances
--concurrency 80        # Requests per instance (1-1000)
--cpu-throttling        # Throttle CPU when idle (default)
--no-cpu-throttling     # Always allocate CPU (for background tasks)
```

### Environment Variables

```bash
--set-env-vars KEY1=VAL1,KEY2=VAL2
--update-env-vars KEY1=VAL1
--remove-env-vars KEY1
--clear-env-vars
```

### Secrets

```bash
# As environment variable
--set-secrets ENV_VAR=SECRET:VERSION

# As mounted file
--set-secrets /path/file=SECRET:VERSION

# Multiple secrets
--set-secrets DB_PASS=db-password:latest,API_KEY=api-key:1
```

### Networking

```bash
--allow-unauthenticated              # Public access
--no-allow-unauthenticated           # Require IAM auth
--ingress all                        # All traffic (default)
--ingress internal                   # Internal only
--ingress internal-and-cloud-load-balancing
--vpc-connector CONNECTOR            # VPC access
--vpc-egress all-traffic             # Route all through VPC
--vpc-egress private-ranges-only     # Only private IP ranges
```

### Service Account

```bash
--service-account SA_EMAIL
```

### Timeout

```bash
--timeout 300           # Request timeout in seconds (max 3600)
```

### Execution Environment

```bash
--execution-environment gen1    # First generation (default)
--execution-environment gen2    # Second generation (full Linux, network filesystem)
```

## Traffic Management

```bash
# Deploy new revision without traffic
gcloud run deploy SERVICE --no-traffic --tag canary

# Route traffic to specific revisions
gcloud run services update-traffic SERVICE \
  --to-revisions=REVISION_A=90,REVISION_B=10 \
  --region REGION

# Route all traffic to latest
gcloud run services update-traffic SERVICE \
  --to-latest --region REGION

# Route by tag
gcloud run services update-traffic SERVICE \
  --to-tags canary=10 --region REGION
```

## Custom Domains

```bash
# Map a custom domain
gcloud run domain-mappings create \
  --service SERVICE \
  --domain example.com \
  --region REGION

# List domain mappings
gcloud run domain-mappings list --region REGION
```

## Jobs (Batch Tasks)

```bash
# Create a job
gcloud run jobs create JOB \
  --image IMAGE \
  --region REGION \
  --tasks 10 \
  --max-retries 3

# Execute a job
gcloud run jobs execute JOB --region REGION

# List job executions
gcloud run jobs executions list --job JOB --region REGION
```

## Viewing Logs

```bash
gcloud run services logs read SERVICE --region REGION --limit 100
gcloud run services logs tail SERVICE --region REGION
```

## Service YAML Format

```yaml
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: my-service
spec:
  template:
    metadata:
      annotations:
        autoscaling.knative.dev/minScale: "1"
        autoscaling.knative.dev/maxScale: "10"
    spec:
      containerConcurrency: 80
      timeoutSeconds: 300
      serviceAccountName: sa@project.iam.gserviceaccount.com
      containers:
        - image: region-docker.pkg.dev/project/repo/image:tag
          ports:
            - containerPort: 8080
          env:
            - name: KEY
              value: "value"
          resources:
            limits:
              memory: 512Mi
              cpu: "1"
```
