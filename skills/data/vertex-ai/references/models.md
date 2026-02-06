# Vertex AI Models Reference

## Pre-Built Models (Model Garden)

### Gemini Models
- `gemini-2.0-flash` - Fast, cost-effective multimodal
- `gemini-2.0-pro` - Best quality for complex tasks
- `gemini-1.5-flash` - Previous generation fast model
- `gemini-1.5-pro` - Previous generation quality model

### Other Google Models
- `text-embedding-005` - Text embeddings
- `multimodalembedding` - Multimodal embeddings
- `imagen-3.0-generate` - Image generation
- `chirp` - Speech-to-text

## Custom Training

### Training Job Types

| Type | Description | Use Case |
|------|-------------|----------|
| Custom Training | Full control, custom containers | Complex models |
| AutoML | Automated ML pipeline | Quick prototyping |
| Hyperparameter Tuning | Automated hyperparameter search | Optimization |

### Custom Container Training

```bash
gcloud ai custom-jobs create \
  --region=REGION \
  --display-name="training-job" \
  --worker-pool-spec=machine-type=n1-standard-8,replica-count=1,container-image-uri=REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG \
  --args="--epochs=50,--learning-rate=0.001"
```

### GPU Training

```bash
gcloud ai custom-jobs create \
  --region=REGION \
  --display-name="gpu-training" \
  --worker-pool-spec=machine-type=n1-standard-8,replica-count=1,accelerator-type=NVIDIA_TESLA_T4,accelerator-count=1,container-image-uri=IMAGE
```

### Distributed Training

```bash
gcloud ai custom-jobs create \
  --region=REGION \
  --display-name="distributed-training" \
  --worker-pool-spec=machine-type=n1-standard-8,replica-count=4,accelerator-type=NVIDIA_TESLA_V100,accelerator-count=2,container-image-uri=IMAGE
```

## Model Registry

```bash
# Upload model
gcloud ai models upload \
  --region=REGION \
  --display-name="my-model-v1" \
  --container-image-uri=SERVING_IMAGE \
  --artifact-uri=gs://BUCKET/model/ \
  --version-aliases=v1,latest

# List models
gcloud ai models list --region=REGION

# Describe model
gcloud ai models describe MODEL_ID --region=REGION

# List model versions
gcloud ai models list-versions MODEL_ID --region=REGION

# Delete model version
gcloud ai models delete-version MODEL_ID \
  --region=REGION \
  --version=VERSION_ID
```

## AutoML

### Tabular Classification

```python
from google.cloud import aiplatform

dataset = aiplatform.TabularDataset.create(
    display_name="my-dataset",
    gcs_source="gs://bucket/data.csv",
)

job = aiplatform.AutoMLTabularTrainingJob(
    display_name="classification-job",
    optimization_prediction_type="classification",
    column_transformations=[...],
)

model = job.run(
    dataset=dataset,
    target_column="label",
    training_fraction_split=0.8,
    validation_fraction_split=0.1,
    test_fraction_split=0.1,
    budget_milli_node_hours=1000,
)
```

### Image Classification

```python
dataset = aiplatform.ImageDataset.create(
    display_name="image-dataset",
    gcs_source="gs://bucket/images/",
)

job = aiplatform.AutoMLImageTrainingJob(
    display_name="image-classifier",
    prediction_type="classification",
    multi_label=False,
)

model = job.run(dataset=dataset, budget_milli_node_hours=8000)
```

## Model Evaluation

```bash
# List evaluations
gcloud ai model-evaluations list \
  --model=MODEL_ID \
  --region=REGION

# Get evaluation metrics
gcloud ai model-evaluations describe EVAL_ID \
  --model=MODEL_ID \
  --region=REGION
```
