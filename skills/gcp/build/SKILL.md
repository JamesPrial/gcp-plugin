---
name: gcp-build
description: This skill should be used when the user asks about "Cloud Build", "cloudbuild.yaml", "CI/CD on GCP", "build triggers", "automated builds", "building Docker images on GCP", or continuous integration and deployment pipelines in Google Cloud.
version: 0.1.0
---

# GCP Cloud Build

## Overview

Cloud Build is a serverless CI/CD platform that executes builds as a series of steps, each running in a Docker container.

## cloudbuild.yaml

### Basic Structure

```yaml
steps:
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '-t', 'REGION-docker.pkg.dev/$PROJECT_ID/REPO/IMAGE:$SHORT_SHA', '.']

  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'REGION-docker.pkg.dev/$PROJECT_ID/REPO/IMAGE:$SHORT_SHA']

  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: 'gcloud'
    args: ['run', 'deploy', 'SERVICE', '--image', 'REGION-docker.pkg.dev/$PROJECT_ID/REPO/IMAGE:$SHORT_SHA', '--region', 'REGION']

options:
  logging: CLOUD_LOGGING_ONLY
```

### Common Builders

| Builder | Purpose |
|---------|---------|
| `gcr.io/cloud-builders/docker` | Build and push Docker images |
| `gcr.io/cloud-builders/gcloud` | Run gcloud commands |
| `gcr.io/google.com/cloudsdktool/cloud-sdk` | Full Cloud SDK |
| `gcr.io/cloud-builders/npm` | Node.js npm commands |
| `gcr.io/cloud-builders/go` | Go build commands |
| `gcr.io/cloud-builders/git` | Git operations |

### Substitutions

Built-in variables available in builds:

| Variable | Description |
|----------|-------------|
| `$PROJECT_ID` | Project ID |
| `$BUILD_ID` | Unique build ID |
| `$COMMIT_SHA` | Full commit SHA |
| `$SHORT_SHA` | First 7 chars of commit SHA |
| `$BRANCH_NAME` | Branch name |
| `$TAG_NAME` | Tag name |
| `$REPO_NAME` | Repository name |

Custom substitutions:

```yaml
substitutions:
  _REGION: us-central1
  _SERVICE_NAME: my-service

steps:
  - name: 'gcr.io/cloud-builders/gcloud'
    args: ['run', 'deploy', '${_SERVICE_NAME}', '--region', '${_REGION}']
```

## Submit a Build

```bash
# Submit from local source
gcloud builds submit --config=cloudbuild.yaml .

# Submit with substitutions
gcloud builds submit --config=cloudbuild.yaml \
  --substitutions=_REGION=us-central1,_SERVICE_NAME=my-app .

# Quick Docker build (no cloudbuild.yaml needed)
gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG .
```

## Build Triggers

### Create a GitHub Trigger

```bash
gcloud builds triggers create github \
  --repo-name=REPO \
  --repo-owner=OWNER \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml \
  --name=deploy-on-push
```

### Trigger Types

- **Push to branch**: `--branch-pattern="^main$"`
- **Push tag**: `--tag-pattern="^v.*"`
- **Pull request**: `--pull-request-pattern="^main$"`
- **Manual**: `--no-require-approval` (trigger via API/console)
- **Pub/Sub**: Triggered by a Pub/Sub message

### List and Manage Triggers

```bash
gcloud builds triggers list
gcloud builds triggers describe TRIGGER_ID
gcloud builds triggers run TRIGGER_ID --branch=main
```

## Build History

```bash
# List recent builds
gcloud builds list --limit=10

# Describe a specific build
gcloud builds describe BUILD_ID

# Stream build logs
gcloud builds log BUILD_ID --stream
```

## Caching

Speed up builds using kaniko cache or explicit caching:

```yaml
steps:
  - name: 'gcr.io/kaniko-project/executor:latest'
    args:
      - '--destination=REGION-docker.pkg.dev/$PROJECT_ID/REPO/IMAGE:$SHORT_SHA'
      - '--cache=true'
      - '--cache-ttl=72h'
```

For full Cloud Build reference, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/build/references/cloud-build.md`.
For trigger configuration details, read `${CLAUDE_PLUGIN_ROOT}/skills/gcp/build/references/cloud-build-triggers.md`.
