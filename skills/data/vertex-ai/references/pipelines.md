# Vertex AI Pipelines Reference

## Overview

Vertex AI Pipelines orchestrates ML workflows using Kubeflow Pipelines SDK or TFX. Pipelines are defined as DAGs of components.

## Kubeflow Pipelines SDK

### Installation

```bash
pip install kfp google-cloud-aiplatform
```

### Define a Pipeline

```python
from kfp import dsl, compiler
from google.cloud import aiplatform

@dsl.component(base_image="python:3.11")
def preprocess_data(input_path: str, output_path: dsl.Output[dsl.Dataset]):
    import pandas as pd
    df = pd.read_csv(input_path)
    df = df.dropna()
    df.to_csv(output_path.path, index=False)

@dsl.component(base_image="python:3.11", packages_to_install=["scikit-learn"])
def train_model(dataset: dsl.Input[dsl.Dataset], model_output: dsl.Output[dsl.Model]):
    import pandas as pd
    from sklearn.ensemble import RandomForestClassifier
    import pickle
    df = pd.read_csv(dataset.path)
    X, y = df.drop("label", axis=1), df["label"]
    model = RandomForestClassifier().fit(X, y)
    with open(model_output.path, "wb") as f:
        pickle.dump(model, f)

@dsl.pipeline(name="training-pipeline")
def training_pipeline(input_path: str):
    preprocess_task = preprocess_data(input_path=input_path)
    train_task = train_model(dataset=preprocess_task.outputs["output_path"])

# Compile
compiler.Compiler().compile(
    pipeline_func=training_pipeline,
    package_path="pipeline.json"
)
```

### Run Pipeline

```python
from google.cloud import aiplatform

aiplatform.init(project="PROJECT", location="REGION")

job = aiplatform.PipelineJob(
    display_name="training-run",
    template_path="pipeline.json",
    pipeline_root="gs://BUCKET/pipeline-root",
    parameter_values={"input_path": "gs://bucket/data.csv"},
)
job.run(service_account="SA_EMAIL")
```

### Run via CLI

```bash
# Submit pipeline
gcloud ai pipelines create \
  --region=REGION \
  --display-name="pipeline-run" \
  --template-uri=gs://BUCKET/pipeline.json \
  --pipeline-root=gs://BUCKET/pipeline-root
```

## Custom Components

### Container Component

```python
@dsl.container_component
def custom_step():
    return dsl.ContainerSpec(
        image="REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG",
        command=["python", "script.py"],
        args=["--input", dsl.PipelineParameterName("input_path")],
    )
```

### Conditional Execution

```python
@dsl.pipeline
def conditional_pipeline(threshold: float):
    eval_task = evaluate_model()
    with dsl.Condition(eval_task.outputs["accuracy"] > threshold):
        deploy_task = deploy_model()
```

### Parallel Execution

```python
@dsl.pipeline
def parallel_pipeline():
    with dsl.ParallelFor(["config1.yaml", "config2.yaml"]) as config:
        train_model(config=config)
```

## Scheduling

```python
from google.cloud.aiplatform import pipeline_jobs

schedule = pipeline_jobs.PipelineJobSchedule(
    pipeline_job=job,
    display_name="weekly-training",
)
schedule.create(
    cron="0 0 * * 0",  # Every Sunday midnight
    max_concurrent_run_count=1,
)
```

## Pipeline Management

```bash
# List pipeline runs
gcloud ai pipelines list --region=REGION

# Describe pipeline run
gcloud ai pipelines describe RUN_ID --region=REGION

# Cancel pipeline run
gcloud ai pipelines cancel RUN_ID --region=REGION

# Delete pipeline run
gcloud ai pipelines delete RUN_ID --region=REGION
```
