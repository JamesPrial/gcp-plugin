# Cloud Storage (GCS) Reference

## Bucket Management

```bash
# Create with specific location and class
gcloud storage buckets create gs://BUCKET \
  --location=US \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access \
  --public-access-prevention

# Update bucket settings
gcloud storage buckets update gs://BUCKET \
  --versioning \
  --lifecycle-file=lifecycle.json

# Describe bucket
gcloud storage buckets describe gs://BUCKET

# List buckets
gcloud storage buckets list --project=PROJECT_ID

# Delete bucket
gcloud storage rm --recursive gs://BUCKET
```

## Object Operations

```bash
# Upload with specific storage class
gcloud storage cp FILE gs://BUCKET/ --storage-class=NEARLINE

# Upload with content type
gcloud storage cp FILE gs://BUCKET/ --content-type=application/json

# Parallel upload (large files)
gcloud storage cp FILE gs://BUCKET/ --parallel-composite-upload-enabled

# Recursive upload
gcloud storage cp --recursive DIR gs://BUCKET/prefix/

# Download
gcloud storage cp gs://BUCKET/OBJECT LOCAL_PATH

# Move/rename
gcloud storage mv gs://BUCKET/OLD gs://BUCKET/NEW

# Delete
gcloud storage rm gs://BUCKET/OBJECT
gcloud storage rm --recursive gs://BUCKET/prefix/

# List with details
gcloud storage ls --long gs://BUCKET/prefix/

# Get object metadata
gcloud storage objects describe gs://BUCKET/OBJECT
```

## Sync

```bash
# Sync local to remote
gcloud storage rsync LOCAL_DIR gs://BUCKET/prefix/ --recursive

# Sync remote to local
gcloud storage rsync gs://BUCKET/prefix/ LOCAL_DIR --recursive

# Sync with delete (mirror)
gcloud storage rsync LOCAL_DIR gs://BUCKET/ --recursive --delete-unmatched-destination-objects

# Dry run
gcloud storage rsync LOCAL_DIR gs://BUCKET/ --recursive --dry-run
```

## Access Control

### Uniform Bucket-Level Access (Recommended)

```bash
# Enable uniform access
gcloud storage buckets update gs://BUCKET --uniform-bucket-level-access

# Grant access via IAM
gcloud storage buckets add-iam-policy-binding gs://BUCKET \
  --member=MEMBER --role=ROLE
```

### Common IAM Roles for Storage

| Role | Permissions |
|------|-------------|
| `roles/storage.objectViewer` | Read objects |
| `roles/storage.objectCreator` | Create objects |
| `roles/storage.objectAdmin` | Full object control |
| `roles/storage.admin` | Full bucket and object control |

### Make Bucket Public

```bash
gcloud storage buckets add-iam-policy-binding gs://BUCKET \
  --member=allUsers \
  --role=roles/storage.objectViewer
```

## Lifecycle Rules

### lifecycle.json

```json
{
  "lifecycle": {
    "rule": [
      {
        "action": {"type": "Delete"},
        "condition": {"age": 365, "isLive": true}
      },
      {
        "action": {"type": "SetStorageClass", "storageClass": "NEARLINE"},
        "condition": {"age": 30, "matchesStorageClass": ["STANDARD"]}
      },
      {
        "action": {"type": "Delete"},
        "condition": {"numNewerVersions": 3, "isLive": false}
      },
      {
        "action": {"type": "AbortIncompleteMultipartUpload"},
        "condition": {"age": 7}
      }
    ]
  }
}
```

```bash
gcloud storage buckets update gs://BUCKET --lifecycle-file=lifecycle.json
```

## CORS Configuration

### cors.json

```json
[
  {
    "origin": ["https://example.com"],
    "method": ["GET", "POST", "PUT", "DELETE"],
    "responseHeader": ["Content-Type", "Authorization"],
    "maxAgeSeconds": 3600
  }
]
```

```bash
gcloud storage buckets update gs://BUCKET --cors-file=cors.json
gcloud storage buckets update gs://BUCKET --clear-cors
```

## Signed URLs

```bash
# Generate signed URL (requires service account key)
gcloud storage sign-url gs://BUCKET/OBJECT \
  --private-key-file=key.json \
  --duration=1h

# With specific HTTP method
gcloud storage sign-url gs://BUCKET/OBJECT \
  --private-key-file=key.json \
  --duration=10m \
  --http-verb=PUT
```

## Versioning

```bash
# Enable versioning
gcloud storage buckets update gs://BUCKET --versioning

# List object versions
gcloud storage ls --all-versions gs://BUCKET/OBJECT

# Restore a previous version
gcloud storage cp gs://BUCKET/OBJECT#GENERATION gs://BUCKET/OBJECT
```

## Notifications

```bash
# Send to Pub/Sub on object changes
gcloud storage buckets notifications create gs://BUCKET \
  --topic=TOPIC \
  --event-types=OBJECT_FINALIZE,OBJECT_DELETE
```
