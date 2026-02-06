---
name: gcp-compute
description: This skill should be used when the user asks to "deploy to Cloud Run", "create a VM", "deploy a Cloud Function", "deploy a container to GCP", "set up serverless on GCP", "manage Compute Engine instances", or needs guidance on choosing between Compute Engine, Cloud Run, and Cloud Functions.
version: 0.1.0
---

# GCP Compute Services

## Choosing the Right Compute Service

### Decision Tree

1. **Need full OS/VM control?** -> Compute Engine
   - Custom kernels, GPU workloads, legacy applications, persistent VMs
2. **Deploying a containerized app or web service?** -> Cloud Run
   - HTTP services, APIs, web backends, containers, source-based deploys
   - Auto-scales to zero, pay per request
3. **Event-driven or short-lived tasks?** -> Cloud Functions
   - HTTP triggers, Pub/Sub, Firestore events, Cloud Storage events
   - Single-purpose functions, gen2 preferred

### Quick Comparison

| Feature | Compute Engine | Cloud Run | Cloud Functions |
|---------|---------------|-----------|-----------------|
| Scale to zero | No | Yes | Yes |
| Container support | Yes | Yes | Yes (gen2) |
| Max request timeout | N/A | 60 min | 60 min (gen2) |
| Min instances | Always 1+ | 0+ | 0+ |
| Pricing | Per hour | Per request + CPU | Per invocation |
| GPU support | Yes | No | No |
| WebSocket | Yes | Yes | No |

## Cloud Run (Most Common)

### Deploy from Source

```bash
gcloud run deploy SERVICE_NAME \
  --source . \
  --region REGION \
  --allow-unauthenticated
```

This auto-builds using Cloud Build (Buildpacks) and deploys.

### Deploy a Container Image

```bash
gcloud run deploy SERVICE_NAME \
  --image REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG \
  --region REGION \
  --allow-unauthenticated
```

### Key Configuration

```bash
# Set environment variables
--set-env-vars KEY1=VALUE1,KEY2=VALUE2

# Use Secret Manager secrets
--set-secrets ENV_VAR=SECRET_NAME:latest

# Resource limits
--memory 512Mi --cpu 1

# Scaling
--min-instances 0 --max-instances 10

# Concurrency
--concurrency 80

# Service account
--service-account SA_EMAIL
```

### Traffic Management

```bash
# Deploy without routing traffic
gcloud run deploy SERVICE --no-traffic --tag canary

# Split traffic between revisions
gcloud run services update-traffic SERVICE \
  --to-revisions REVISION1=90,REVISION2=10
```

For full Cloud Run reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/compute/references/cloud-run.md`.

## Cloud Functions

### Deploy gen2 Function (Preferred)

```bash
gcloud functions deploy FUNCTION_NAME \
  --gen2 \
  --runtime nodejs20 \
  --trigger-http \
  --region REGION \
  --entry-point ENTRY_POINT \
  --allow-unauthenticated
```

### Common Triggers

```bash
# HTTP trigger
--trigger-http

# Pub/Sub trigger
--trigger-topic TOPIC_NAME

# Cloud Storage trigger
--trigger-event-filters="type=google.cloud.storage.object.v1.finalized" \
--trigger-event-filters="bucket=BUCKET_NAME"

# Firestore trigger (gen2 via Eventarc)
--trigger-event-filters="type=google.cloud.firestore.document.v1.written" \
--trigger-event-filters="database=(default)" \
--trigger-event-filters-path-pattern="document=users/{userId}"
```

### Runtimes

- Node.js: `nodejs18`, `nodejs20`, `nodejs22`
- Python: `python311`, `python312`
- Go: `go121`, `go122`
- Java: `java17`, `java21`

For full Cloud Functions reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/compute/references/cloud-functions.md`.

## Compute Engine

### Create an Instance

```bash
gcloud compute instances create INSTANCE_NAME \
  --zone ZONE \
  --machine-type e2-medium \
  --image-family debian-12 \
  --image-project debian-cloud \
  --boot-disk-size 20GB
```

### SSH Access

```bash
gcloud compute ssh INSTANCE_NAME --zone ZONE
```

### Common Machine Types

- `e2-micro` / `e2-small` / `e2-medium` - Cost-effective, general purpose
- `n2-standard-2/4/8` - Balanced compute
- `c2-standard-4/8` - Compute-optimized
- `a2-highgpu-1g` - GPU workloads

For full Compute Engine reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/compute/references/compute-engine.md`.

## Common Patterns

### Service-to-Service Authentication

Cloud Run and Cloud Functions services authenticate to each other using IAM:

```bash
# Grant invoker role to calling service's SA
gcloud run services add-iam-policy-binding TARGET_SERVICE \
  --member="serviceAccount:CALLING_SA@PROJECT.iam.gserviceaccount.com" \
  --role="roles/run.invoker" \
  --region REGION
```

### Using Secret Manager

```bash
# Create a secret
gcloud secrets create SECRET_NAME --data-file=./secret.txt

# Reference in Cloud Run
gcloud run deploy SERVICE --set-secrets ENV_VAR=SECRET_NAME:latest

# Reference in Cloud Functions
gcloud functions deploy FUNC --set-secrets ENV_VAR=SECRET_NAME:latest
```
