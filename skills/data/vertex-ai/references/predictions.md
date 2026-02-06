# Vertex AI Predictions Reference

## Endpoint Management

```bash
# Create endpoint
gcloud ai endpoints create \
  --region=REGION \
  --display-name="prediction-endpoint"

# List endpoints
gcloud ai endpoints list --region=REGION

# Describe endpoint
gcloud ai endpoints describe ENDPOINT_ID --region=REGION

# Delete endpoint
gcloud ai endpoints delete ENDPOINT_ID --region=REGION
```

## Deploy Model to Endpoint

```bash
# Deploy with autoscaling
gcloud ai endpoints deploy-model ENDPOINT_ID \
  --region=REGION \
  --model=MODEL_ID \
  --display-name="v1-deployment" \
  --machine-type=n1-standard-4 \
  --min-replica-count=1 \
  --max-replica-count=10 \
  --traffic-split=0=100

# Deploy with GPU
gcloud ai endpoints deploy-model ENDPOINT_ID \
  --region=REGION \
  --model=MODEL_ID \
  --machine-type=n1-standard-4 \
  --accelerator-type=NVIDIA_TESLA_T4 \
  --accelerator-count=1 \
  --min-replica-count=1

# Traffic splitting (A/B testing)
gcloud ai endpoints deploy-model ENDPOINT_ID \
  --region=REGION \
  --model=NEW_MODEL_ID \
  --traffic-split=0=90,NEW_DEPLOYED_MODEL_ID=10
```

## Online Predictions

### REST API

```bash
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  "https://REGION-aiplatform.googleapis.com/v1/projects/PROJECT/locations/REGION/endpoints/ENDPOINT_ID:predict" \
  -d '{
    "instances": [
      {"feature1": 1.0, "feature2": "value"}
    ]
  }'
```

### gcloud CLI

```bash
gcloud ai endpoints predict ENDPOINT_ID \
  --region=REGION \
  --json-request=request.json
```

request.json:
```json
{
  "instances": [
    {"feature1": 1.0, "feature2": "value"},
    {"feature1": 2.0, "feature2": "other"}
  ]
}
```

### Python SDK

```python
from google.cloud import aiplatform

endpoint = aiplatform.Endpoint(ENDPOINT_ID)
predictions = endpoint.predict(
    instances=[
        {"feature1": 1.0, "feature2": "value"},
    ]
)
print(predictions.predictions)
```

## Batch Predictions

```bash
gcloud ai batch-prediction-jobs create \
  --region=REGION \
  --display-name="batch-predict" \
  --model=MODEL_ID \
  --input-format=jsonl \
  --gcs-source=gs://BUCKET/input.jsonl \
  --output-format=jsonl \
  --gcs-destination-prefix=gs://BUCKET/output/ \
  --machine-type=n1-standard-4 \
  --max-replica-count=5
```

### Input Format (JSONL)

```jsonl
{"feature1": 1.0, "feature2": "value"}
{"feature1": 2.0, "feature2": "other"}
```

### Managing Batch Jobs

```bash
# List batch jobs
gcloud ai batch-prediction-jobs list --region=REGION

# Describe job
gcloud ai batch-prediction-jobs describe JOB_ID --region=REGION

# Cancel job
gcloud ai batch-prediction-jobs cancel JOB_ID --region=REGION
```

## Generative AI Predictions

### Gemini

```bash
# Text generation
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  "https://REGION-aiplatform.googleapis.com/v1/projects/PROJECT/locations/REGION/publishers/google/models/gemini-2.0-flash:generateContent" \
  -d '{
    "contents": [{"role": "user", "parts": [{"text": "Explain quantum computing"}]}],
    "generationConfig": {
      "temperature": 0.7,
      "maxOutputTokens": 1024,
      "topP": 0.9
    }
  }'
```

### Embeddings

```bash
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  "https://REGION-aiplatform.googleapis.com/v1/projects/PROJECT/locations/REGION/publishers/google/models/text-embedding-005:predict" \
  -d '{
    "instances": [{"content": "What is machine learning?"}]
  }'
```

## Model Monitoring

```bash
# Create monitoring job
gcloud ai model-monitoring-jobs create \
  --region=REGION \
  --display-name="monitor-v1" \
  --endpoint=ENDPOINT_ID \
  --prediction-sampling-rate=0.1 \
  --feature-thresholds=feature1=0.3,feature2=0.3

# List monitoring jobs
gcloud ai model-monitoring-jobs list --region=REGION
```

## Undeploy and Cleanup

```bash
# Undeploy model from endpoint
gcloud ai endpoints undeploy-model ENDPOINT_ID \
  --region=REGION \
  --deployed-model-id=DEPLOYED_MODEL_ID

# Delete endpoint (must undeploy all models first)
gcloud ai endpoints delete ENDPOINT_ID --region=REGION
```
