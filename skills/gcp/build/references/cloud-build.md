# Cloud Build Reference

## cloudbuild.yaml Full Syntax

```yaml
steps:
  - name: 'BUILDER_IMAGE'       # Docker image for this step
    id: 'step-id'               # Optional unique identifier
    entrypoint: 'COMMAND'       # Override default entrypoint
    args: ['ARG1', 'ARG2']      # Command arguments
    env: ['KEY=VALUE']          # Environment variables
    dir: '/workspace/subdir'    # Working directory
    waitFor: ['step-id']        # Dependencies (parallel execution)
    timeout: '120s'             # Step timeout
    secretEnv: ['SECRET_VAR']   # Secret Manager references

images:
  - 'REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG'

artifacts:
  objects:
    location: 'gs://BUCKET/'
    paths: ['output.tar.gz']

options:
  machineType: 'E2_HIGHCPU_8'
  diskSizeGb: 200
  logging: CLOUD_LOGGING_ONLY
  substitutionOption: 'ALLOW_LOOSE'

timeout: '3600s'

substitutions:
  _CUSTOM_VAR: 'default_value'

availableSecrets:
  secretManager:
    - versionName: projects/PROJECT/secrets/SECRET/versions/latest
      env: 'SECRET_VAR'
```

## Step Execution Order

By default, steps run sequentially. Use `waitFor` for parallel execution:

```yaml
steps:
  # These run in parallel
  - name: 'node'
    id: 'test'
    args: ['npm', 'test']
    waitFor: ['-']  # Start immediately

  - name: 'node'
    id: 'lint'
    args: ['npm', 'run', 'lint']
    waitFor: ['-']

  # This waits for both to complete
  - name: 'gcr.io/cloud-builders/docker'
    id: 'build'
    args: ['build', '-t', 'IMAGE', '.']
    waitFor: ['test', 'lint']
```

## Common Builders

```yaml
# Docker operations
- name: 'gcr.io/cloud-builders/docker'
  args: ['build', '-t', 'IMAGE', '.']

# gcloud commands
- name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
  entrypoint: 'gcloud'
  args: ['run', 'deploy', 'SERVICE', '--image', 'IMAGE']

# kubectl
- name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
  entrypoint: 'kubectl'
  args: ['apply', '-f', 'k8s/']

# npm
- name: 'node:20'
  entrypoint: 'npm'
  args: ['install']

# Go
- name: 'golang:1.22'
  args: ['go', 'build', '-o', 'app', '.']

# Python
- name: 'python:3.12'
  entrypoint: 'pip'
  args: ['install', '-r', 'requirements.txt']
```

## Secret Manager Integration

```yaml
steps:
  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '--build-arg', 'TOKEN=$$SECRET_TOKEN', '-t', 'IMAGE', '.']
    secretEnv: ['SECRET_TOKEN']

availableSecrets:
  secretManager:
    - versionName: projects/PROJECT/secrets/my-secret/versions/latest
      env: 'SECRET_TOKEN'
```

## Build Machine Types

| Type | vCPUs | Memory | Use Case |
|------|-------|--------|----------|
| `E2_MEDIUM` (default) | 1 | 4 GB | Small builds |
| `E2_HIGHCPU_8` | 8 | 8 GB | Standard builds |
| `E2_HIGHCPU_32` | 32 | 32 GB | Large builds |
| `N1_HIGHCPU_8` | 8 | 7.2 GB | Legacy option |
| `N1_HIGHCPU_32` | 32 | 28.8 GB | Very large builds |

```yaml
options:
  machineType: 'E2_HIGHCPU_8'
```

## Submit Commands

```bash
# Submit with config file
gcloud builds submit --config=cloudbuild.yaml .

# Quick Docker build
gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT/REPO/IMAGE .

# With substitutions
gcloud builds submit --config=cloudbuild.yaml \
  --substitutions=_VAR1=value1,_VAR2=value2 .

# From GCS source
gcloud builds submit --config=cloudbuild.yaml \
  --gcs-source-staging-dir=gs://BUCKET/staging gs://BUCKET/source.tar.gz

# No source (for builds that pull from git)
gcloud builds submit --no-source --config=cloudbuild.yaml

# View build logs
gcloud builds log BUILD_ID
gcloud builds log BUILD_ID --stream
```

## Caching Strategies

### Docker Layer Cache

```yaml
steps:
  - name: 'gcr.io/cloud-builders/docker'
    args: ['pull', 'IMAGE:latest']
    allowFailure: true

  - name: 'gcr.io/cloud-builders/docker'
    args: ['build', '--cache-from', 'IMAGE:latest', '-t', 'IMAGE:$SHORT_SHA', '-t', 'IMAGE:latest', '.']
```

### Kaniko Cache

```yaml
steps:
  - name: 'gcr.io/kaniko-project/executor:latest'
    args:
      - '--destination=IMAGE:$SHORT_SHA'
      - '--cache=true'
      - '--cache-ttl=72h'
```

### npm/pip Cache via GCS

```yaml
steps:
  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: 'bash'
    args:
      - '-c'
      - 'gsutil cp gs://BUCKET/node_modules.tar.gz . && tar xf node_modules.tar.gz || true'

  - name: 'node:20'
    entrypoint: 'npm'
    args: ['ci']

  - name: 'gcr.io/google.com/cloudsdktool/cloud-sdk'
    entrypoint: 'bash'
    args:
      - '-c'
      - 'tar czf node_modules.tar.gz node_modules && gsutil cp node_modules.tar.gz gs://BUCKET/'
```
