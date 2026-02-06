---
name: gcp-vertex-ai
description: This skill should be used when the user asks about "Vertex AI", "machine learning on GCP", "model training", "model deployment", "Gemini API on GCP", "predictions", "ML pipelines", "AutoML", or any AI/ML workloads on Google Cloud Platform.
version: 0.1.0
---

# Vertex AI

## Overview

Vertex AI is GCP's unified ML platform. It covers the full ML lifecycle: data preparation, training, deployment, and monitoring. Also provides access to Google's generative AI models (Gemini).

## Generative AI (Gemini API)

### Using gcloud

```bash
# Send a prompt to Gemini
gcloud ai models predict \
  --region=REGION \
  --model=gemini-2.0-flash \
  --json-request=request.json
```

### REST API

```bash
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  "https://REGION-aiplatform.googleapis.com/v1/projects/PROJECT/locations/REGION/publishers/google/models/gemini-2.0-flash:generateContent" \
  -d '{
    "contents": [{"role": "user", "parts": [{"text": "Hello"}]}]
  }'
```

### Client Libraries

```python
from google.cloud import aiplatform
import vertexai
from vertexai.generative_models import GenerativeModel

vertexai.init(project="PROJECT", location="REGION")
model = GenerativeModel("gemini-2.0-flash")
response = model.generate_content("Hello")
print(response.text)
```

## Custom Model Training

### Create a Custom Training Job

```bash
gcloud ai custom-jobs create \
  --region=REGION \
  --display-name="training-job" \
  --worker-pool-spec=machine-type=n1-standard-4,replica-count=1,container-image-uri=gcr.io/cloud-aiplatform/training/tf-cpu.2-12:latest \
  --args="--epochs=10,--batch-size=32"
```

### Using Custom Containers

```bash
gcloud ai custom-jobs create \
  --region=REGION \
  --display-name="custom-training" \
  --worker-pool-spec=machine-type=n1-standard-8,replica-count=1,container-image-uri=REGION-docker.pkg.dev/PROJECT/REPO/TRAINING-IMAGE:TAG
```

## Model Deployment

### Upload Model

```bash
gcloud ai models upload \
  --region=REGION \
  --display-name="my-model" \
  --container-image-uri=REGION-docker.pkg.dev/PROJECT/REPO/SERVING-IMAGE:TAG \
  --artifact-uri=gs://BUCKET/model-artifacts/
```

### Create Endpoint

```bash
gcloud ai endpoints create \
  --region=REGION \
  --display-name="my-endpoint"
```

### Deploy Model to Endpoint

```bash
gcloud ai endpoints deploy-model ENDPOINT_ID \
  --region=REGION \
  --model=MODEL_ID \
  --display-name="deployment" \
  --machine-type=n1-standard-4 \
  --min-replica-count=1 \
  --max-replica-count=5
```

### Get Predictions

```bash
gcloud ai endpoints predict ENDPOINT_ID \
  --region=REGION \
  --json-request=request.json
```

## AutoML

### Image Classification

```bash
gcloud ai models create \
  --region=REGION \
  --display-name="image-classifier" \
  --dataset=DATASET_ID \
  --training-budget=8 \
  --model-type=CLOUD
```

### Text Classification

```bash
gcloud ai models create \
  --region=REGION \
  --display-name="text-classifier" \
  --dataset=DATASET_ID
```

## Vertex AI Pipelines

Run ML pipelines using Kubeflow Pipelines or TFX:

```python
from google.cloud import aiplatform

aiplatform.init(project="PROJECT", location="REGION")

job = aiplatform.PipelineJob(
    display_name="my-pipeline",
    template_path="pipeline.json",
    pipeline_root="gs://BUCKET/pipeline-root",
)
job.run()
```

## Model Management

```bash
# List models
gcloud ai models list --region=REGION

# Describe model
gcloud ai models describe MODEL_ID --region=REGION

# List endpoints
gcloud ai endpoints list --region=REGION

# Undeploy model
gcloud ai endpoints undeploy-model ENDPOINT_ID \
  --region=REGION \
  --deployed-model-id=DEPLOYED_MODEL_ID

# Delete model
gcloud ai models delete MODEL_ID --region=REGION
```

For model management details, read `${CLAUDE_PLUGIN_ROOT}/skills/data/vertex-ai/references/models.md`.
For pipeline patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/data/vertex-ai/references/pipelines.md`.
For prediction patterns, read `${CLAUDE_PLUGIN_ROOT}/skills/data/vertex-ai/references/predictions.md`.
