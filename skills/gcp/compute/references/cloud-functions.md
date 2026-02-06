# Cloud Functions Reference

## Gen2 vs Gen1

Gen2 is the recommended version. It is built on Cloud Run.

| Feature | Gen1 | Gen2 |
|---------|------|------|
| Max timeout | 9 min (HTTP), 10 min (event) | 60 min |
| Max instances | 3000 | 1000 (configurable) |
| Max memory | 8 GB | 32 GB |
| Concurrency | 1 | Up to 1000 |
| Min instances | Yes | Yes |
| Traffic splitting | No | Yes |
| Event triggers | Native | Via Eventarc |
| VPC connector | Yes | Yes |

## Deployment

### HTTP Function

```bash
gcloud functions deploy FUNCTION \
  --gen2 \
  --runtime=nodejs20 \
  --region=REGION \
  --source=. \
  --entry-point=HANDLER \
  --trigger-http \
  --allow-unauthenticated \
  --memory=256Mi \
  --timeout=60s
```

### Pub/Sub Trigger

```bash
gcloud functions deploy FUNCTION \
  --gen2 \
  --runtime=python312 \
  --trigger-topic=TOPIC_NAME \
  --region=REGION \
  --entry-point=HANDLER
```

### Cloud Storage Trigger

```bash
gcloud functions deploy FUNCTION \
  --gen2 \
  --runtime=nodejs20 \
  --trigger-event-filters="type=google.cloud.storage.object.v1.finalized" \
  --trigger-event-filters="bucket=BUCKET" \
  --region=REGION \
  --entry-point=HANDLER
```

### Firestore Trigger

```bash
gcloud functions deploy FUNCTION \
  --gen2 \
  --runtime=nodejs20 \
  --trigger-event-filters="type=google.cloud.firestore.document.v1.written" \
  --trigger-event-filters="database=(default)" \
  --trigger-event-filters-path-pattern="document=users/{userId}" \
  --region=REGION \
  --entry-point=HANDLER
```

### Scheduled Function

```bash
# Create a Pub/Sub topic and Cloud Scheduler job
gcloud functions deploy FUNCTION \
  --gen2 \
  --runtime=nodejs20 \
  --trigger-topic=SCHEDULED_TOPIC \
  --region=REGION

gcloud scheduler jobs create pubsub SCHEDULE_JOB \
  --topic=SCHEDULED_TOPIC \
  --schedule="0 * * * *" \
  --message-body="{}"
```

## Runtimes

| Language | Runtime IDs |
|----------|-------------|
| Node.js | `nodejs18`, `nodejs20`, `nodejs22` |
| Python | `python311`, `python312` |
| Go | `go121`, `go122` |
| Java | `java17`, `java21` |
| .NET | `dotnet8` |
| Ruby | `ruby33` |
| PHP | `php83` |

## Configuration

```bash
# Memory and CPU
--memory=256Mi              # 128Mi to 32Gi
--cpu=1                     # 0.083 to 8

# Timeout
--timeout=60s               # Max 540s (gen1) or 3600s (gen2)

# Concurrency (gen2 only)
--concurrency=1             # 1 to 1000

# Min/max instances
--min-instances=0
--max-instances=100

# Service account
--service-account=SA_EMAIL

# VPC connector
--vpc-connector=CONNECTOR
--egress-settings=all

# Retry on failure (event triggers only)
--retry
```

## Environment Variables and Secrets

```bash
# Set environment variables
--set-env-vars KEY1=VALUE1,KEY2=VALUE2

# Use Secret Manager
--set-secrets ENV_VAR=SECRET_NAME:latest
--set-secrets /mount/path=SECRET_NAME:latest
```

## Node.js Function Examples

### HTTP Function

```javascript
const functions = require('@google-cloud/functions-framework');

functions.http('handler', (req, res) => {
  res.send('Hello World');
});
```

### CloudEvent Function (gen2)

```javascript
const functions = require('@google-cloud/functions-framework');

functions.cloudEvent('handler', (cloudEvent) => {
  console.log('Event:', cloudEvent.data);
});
```

## Python Function Examples

### HTTP Function

```python
import functions_framework

@functions_framework.http
def handler(request):
    return "Hello World"
```

### CloudEvent Function

```python
import functions_framework

@functions_framework.cloud_event
def handler(cloud_event):
    print(f"Event: {cloud_event.data}")
```

## Managing Functions

```bash
# List functions
gcloud functions list --gen2 --region=REGION

# Describe function
gcloud functions describe FUNCTION --gen2 --region=REGION

# View logs
gcloud functions logs read FUNCTION --gen2 --region=REGION --limit=50

# Delete function
gcloud functions delete FUNCTION --gen2 --region=REGION

# Call a function (HTTP)
gcloud functions call FUNCTION --gen2 --region=REGION --data='{"key":"value"}'
```

## Local Development

```bash
# Install Functions Framework
npm install @google-cloud/functions-framework

# Run locally
npx functions-framework --target=handler --port=8080

# Python
pip install functions-framework
functions-framework --target=handler --port=8080
```
