---
name: gcp-storage
description: This skill should be used when the user asks about "Cloud Storage", "GCS buckets", "upload files to GCP", "gsutil", "gcloud storage", "Artifact Registry", "container registry", "Docker images on GCP", or managing objects, buckets, lifecycle policies, or package repositories in Google Cloud.
version: 0.1.0
---

# GCP Storage Services

## Cloud Storage (GCS)

### Bucket Operations

```bash
# Create a bucket
gcloud storage buckets create gs://BUCKET_NAME \
  --location=REGION \
  --uniform-bucket-level-access

# List buckets
gcloud storage buckets list

# Describe bucket
gcloud storage buckets describe gs://BUCKET_NAME

# Delete a bucket (must be empty)
gcloud storage rm --recursive gs://BUCKET_NAME
```

### Object Operations

```bash
# Upload a file
gcloud storage cp LOCAL_FILE gs://BUCKET_NAME/path/

# Upload a directory recursively
gcloud storage cp --recursive LOCAL_DIR gs://BUCKET_NAME/path/

# Download a file
gcloud storage cp gs://BUCKET_NAME/path/file LOCAL_PATH

# List objects
gcloud storage ls gs://BUCKET_NAME/path/

# Delete an object
gcloud storage rm gs://BUCKET_NAME/path/file

# Sync a directory
gcloud storage rsync LOCAL_DIR gs://BUCKET_NAME/path/ --recursive
```

### Access Control

```bash
# Make a bucket publicly readable
gcloud storage buckets add-iam-policy-binding gs://BUCKET_NAME \
  --member=allUsers \
  --role=roles/storage.objectViewer

# Grant access to a service account
gcloud storage buckets add-iam-policy-binding gs://BUCKET_NAME \
  --member=serviceAccount:SA@PROJECT.iam.gserviceaccount.com \
  --role=roles/storage.objectAdmin
```

### Lifecycle Rules

Set lifecycle rules to automatically transition or delete objects:

```json
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {"age": 365}
      },
      {
        "action": {"type": "SetStorageClass", "storageClass": "NEARLINE"},
        "condition": {"age": 30}
      }
    ]
  }
}
```

### Signed URLs

Generate time-limited access URLs:

```bash
gcloud storage sign-url gs://BUCKET/OBJECT \
  --duration=1h \
  --private-key-file=KEY.json
```

### CORS Configuration

```json
[{
  "origin": ["https://example.com"],
  "method": ["GET", "POST"],
  "responseHeader": ["Content-Type"],
  "maxAgeSeconds": 3600
}]
```

For full Cloud Storage reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/storage/references/cloud-storage.md`.

## Artifact Registry

Artifact Registry stores Docker images, language packages, and OS packages.

### Docker Repository

```bash
# Create a Docker repository
gcloud artifacts repositories create REPO_NAME \
  --repository-format=docker \
  --location=REGION \
  --description="Docker images"

# Configure Docker auth
gcloud auth configure-docker REGION-docker.pkg.dev

# Tag and push an image
docker tag IMAGE REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG
docker push REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG

# List images
gcloud artifacts docker images list REGION-docker.pkg.dev/PROJECT/REPO
```

### Language Package Repositories

```bash
# Create npm repository
gcloud artifacts repositories create REPO --repository-format=npm --location=REGION

# Create Python repository
gcloud artifacts repositories create REPO --repository-format=python --location=REGION

# Create Maven repository
gcloud artifacts repositories create REPO --repository-format=maven --location=REGION
```

### Cleanup Policies

```bash
# Delete untagged images older than 30 days
gcloud artifacts repositories set-cleanup-policies REPO \
  --location=REGION \
  --policy=cleanup-policy.json
```

For full Artifact Registry reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/storage/references/artifact-registry.md`.

## Storage Class Selection

| Class | Use Case | Min Duration | Cost |
|-------|----------|-------------|------|
| Standard | Frequently accessed | None | Highest |
| Nearline | Once per month | 30 days | Lower |
| Coldline | Once per quarter | 90 days | Even lower |
| Archive | Once per year | 365 days | Lowest |
